# Render one version of the JeSLIB Data in Action paper and check it against
# the journal's limits.
#
#   Rscript paper/render.R paper/drafts/v1.qmd
#   Rscript paper/render.R vignettes/articles/jeslib-data-paper.qmd
#
# Writes paper/out/<name>.docx (with the look of the JeSLIB template) and
# paper/out/<name>.html, refreshes paper/references.bib from the Zotero
# collection when Zotero is running, and reports:
# - words of the main text (limit 1,000) and of the abstract (limit 250),
# - tables (only Table 1 is allowed) and figures (none are allowed),
# - whether the title contains "data" or "dataset",
# - whether every citation key is in references.bib,
# - whether the version DOI is still pending.
# Exits with status 1 when a limit is broken.

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1) stop("Usage: Rscript paper/render.R <file.qmd>", call. = FALSE)

root <- rprojroot::find_package_root_file()
paper <- file.path(root, "paper")
input <- normalizePath(args[[1]], mustWork = TRUE)
name <- tools::file_path_sans_ext(basename(input))
out_dir <- file.path(paper, "out")
dir.create(out_dir, showWarnings = FALSE)

# Quarto is not on the shell PATH on the maintainer's machine; fall back to
# the copy bundled with RStudio.
quarto <- Sys.getenv("QUARTO_PATH", Sys.which("quarto"))
if (!nzchar(quarto)) quarto <- "/Applications/RStudio.app/Contents/Resources/app/quarto/bin/quarto"
if (!file.exists(quarto)) stop("Quarto not found; set QUARTO_PATH.", call. = FALSE)

# Refresh the bibliography from the Zotero collection man-data-washopenresearch
# through Better BibTeX. Without Zotero the committed file is used as it is.
bib_url <- "http://127.0.0.1:23119/better-bibtex/export/collection?/1/BHBLXCUV.bibtex"
bib <- tryCatch(readLines(url(bib_url), warn = FALSE), error = function(e) NULL)
if (length(bib) > 0 && any(startsWith(bib, "@"))) {
  writeLines(bib, file.path(paper, "references.bib"))
  message("references.bib refreshed from Zotero (", sum(startsWith(bib, "@")), " entries)")
} else {
  message("Zotero not reachable; using the committed references.bib")
}

# The bibliography and the citation style are set in each file's YAML
# header: passed with -M alone, Quarto does not run citeproc and the
# citations stay as raw keys.
meta <- character()
render <- function(to, ext, extra = character()) {
  # Quarto writes the output into the working directory, so run it from the
  # folder of the input.
  old <- setwd(dirname(input))
  on.exit(setwd(old))
  status <- system2(quarto, c("render", shQuote(basename(input)), "--to", to, meta, extra,
                              "--output", paste0(name, ".", ext), "--quiet"))
  if (status != 0) stop("quarto render --to ", to, " failed", call. = FALSE)
  # Quarto writes next to the input; move the result into paper/out.
  produced <- file.path(dirname(input), paste0(name, ".", ext))
  invisible(file.rename(produced, file.path(out_dir, paste0(name, ".", ext))))
}
# The journal's template sets its look on each paragraph and leaves the styles
# at the Word defaults, so Pandoc, which reads styles only, would not pick it
# up. reference_doc() writes a copy of the template whose styles carry that
# look: Times New Roman 12 point with double line spacing for the text, black
# Times New Roman headings, bold labels for the subheadings, a table style
# with a grid and a bold header row, and page numbers in the footer. The template file stays as the
# journal provides it.
edit_docx <- function(docx, out, edit) {
  dir <- tempfile("docx")
  utils::unzip(docx, exdir = dir)
  edit(dir)
  target <- file.path(normalizePath(dirname(out)), basename(out))
  unlink(target)
  old <- setwd(dir)
  on.exit(setwd(old))
  files <- list.files(all.files = TRUE, recursive = TRUE)
  # Word expects the content types first
  files <- c("[Content_Types].xml", setdiff(files, "[Content_Types].xml"))
  status <- system2("zip", c("-q", "-X", shQuote(target), shQuote(files)))
  if (status != 0) stop("zip failed for ", out, call. = FALSE)
  invisible(out)
}
read_xml_text <- function(path) paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
replace_once <- function(x, pattern, replacement) {
  if (lengths(regmatches(x, gregexpr(pattern, x, perl = TRUE))) != 1) {
    stop("Template has changed: expected one match for ", pattern, call. = FALSE)
  }
  sub(pattern, replacement, x, perl = TRUE)
}
reference_doc <- function(template, out) {
  times <- '<w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman"/>'
  edit_docx(template, out, function(dir) {
    path <- file.path(dir, "word", "styles.xml")
    x <- read_xml_text(path)
    x <- replace_once(
      x, '(<w:style [^>]*w:styleId="Normal">.*?<w:qFormat/>)(</w:style>)',
      paste0('\\1<w:pPr><w:spacing w:line="480" w:lineRule="auto"/></w:pPr><w:rPr>', times,
             '<w:sz w:val="24"/><w:szCs w:val="24"/></w:rPr>\\2')
    )
    x <- replace_once(
      x, '(<w:style [^>]*w:styleId="Heading1">.*?)<w:rPr>.*?</w:rPr>(</w:style>)',
      paste0('\\1<w:rPr>', times, '<w:color w:val="auto"/><w:sz w:val="32"/><w:szCs w:val="32"/></w:rPr>\\2')
    )
    x <- replace_once(
      x, '(<w:style [^>]*w:styleId="Heading2">.*?)<w:pPr>.*?</w:pPr><w:rPr>.*?</w:rPr>(</w:style>)',
      paste0('\\1<w:pPr><w:keepNext/><w:keepLines/><w:outlineLvl w:val="1"/></w:pPr><w:rPr>', times,
             '<w:b/><w:bCs/><w:color w:val="auto"/><w:sz w:val="24"/><w:szCs w:val="24"/></w:rPr>\\2')
    )
    # Line numbers follow the Normal style. In the template they stand in the
    # default font at 11 point, so the style for them says so.
    x <- replace_once(
      x, '(<w:style [^>]*w:styleId="LineNumber">.*?)(</w:style>)',
      paste0('\\1<w:rPr><w:rFonts w:asciiTheme="minorHAnsi" w:hAnsiTheme="minorHAnsi" w:cstheme="minorBidi"/>',
             '<w:sz w:val="22"/><w:szCs w:val="22"/></w:rPr>\\2')
    )
    # Pandoc gives every table the style "Table"
    table_style <- paste0(
      '<w:style w:type="table" w:customStyle="1" w:styleId="Table"><w:name w:val="Table"/>',
      '<w:basedOn w:val="TableGrid"/><w:tblStylePr w:type="firstRow"><w:rPr><w:b/><w:bCs/></w:rPr></w:tblStylePr></w:style>'
    )
    x <- replace_once(x, "</w:styles>", paste0(table_style, "</w:styles>"))
    writeLines(x, path, useBytes = TRUE)

    # The guidelines ask for numbered pages and the template has none: a
    # footer with the page number, centred. Pandoc takes over the footer of
    # the reference file.
    footer <- paste0(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>',
      '<w:ftr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">',
      '<w:p><w:pPr><w:spacing w:after="0" w:line="240" w:lineRule="auto"/><w:jc w:val="center"/></w:pPr>',
      '<w:r><w:fldChar w:fldCharType="begin"/></w:r><w:r><w:instrText xml:space="preserve"> PAGE </w:instrText></w:r>',
      '<w:r><w:fldChar w:fldCharType="separate"/></w:r><w:r><w:t>1</w:t></w:r><w:r><w:fldChar w:fldCharType="end"/></w:r>',
      '</w:p></w:ftr>'
    )
    writeLines(footer, file.path(dir, "word", "footer1.xml"), useBytes = TRUE)
    path <- file.path(dir, "word", "_rels", "document.xml.rels")
    x <- replace_once(read_xml_text(path), "</Relationships>", paste0(
      '<Relationship Id="rIdPageFooter" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" ',
      'Target="footer1.xml"/></Relationships>'
    ))
    writeLines(x, path, useBytes = TRUE)
    path <- file.path(dir, "[Content_Types].xml")
    x <- replace_once(read_xml_text(path), "</Types>", paste0(
      '<Override PartName="/word/footer1.xml" ',
      'ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"/></Types>'
    ))
    writeLines(x, path, useBytes = TRUE)
    path <- file.path(dir, "word", "document.xml")
    x <- replace_once(read_xml_text(path), "(<w:sectPr[^>]*>)(?=<w:pgSz)",
                      '\\1<w:footerReference w:type="default" r:id="rIdPageFooter"/>')
    writeLines(x, path, useBytes = TRUE)
  })
}
# The template starts with "Article Information" and has no title line above
# it, so the title block that Pandoc writes from the YAML header is removed.
drop_title_block <- function(docx) {
  edit_docx(docx, docx, function(dir) {
    path <- file.path(dir, "word", "document.xml")
    x <- read_xml_text(path)
    x <- gsub('(?s)<w:p>(?:(?!</w:p>).)*?<w:pStyle w:val="Title" ?/>.*?</w:p>', "", x, perl = TRUE)
    writeLines(x, path, useBytes = TRUE)
  })
}

reference <- reference_doc(file.path(paper, "jeslib-template.docx"), file.path(tempdir(), "jeslib-reference.docx"))
render("docx", "docx", c("-M", paste0("reference-doc=", reference)))
drop_title_block(file.path(out_dir, paste0(name, ".docx")))
render("html", "html", c("-M", "embed-resources=true"))

# Check the rendered Word file, which is what the journal receives.
docx <- file.path(out_dir, paste0(name, ".docx"))
log <- system2(quarto, c("pandoc", shQuote(docx), "-t", "plain", "-o", "/dev/null",
                         "-L", shQuote(file.path(paper, "wordcount.lua"))),
               stdout = TRUE, stderr = TRUE)
line <- grep("^WORDCOUNT", log, value = TRUE)
if (length(line) != 1) stop("Word count failed:\n", paste(log, collapse = "\n"), call. = FALSE)
wc <- jsonlite::fromJSON(sub("^WORDCOUNT", "", line))

# A citation key that is missing from references.bib shows as "(key?)"
plain <- system2(quarto, c("pandoc", shQuote(docx), "-t", "plain", "--wrap=none"), stdout = TRUE)
unresolved <- unique(unlist(regmatches(plain, gregexpr("[A-Za-z0-9_:-]+(?=\\?[);,\\]])", plain, perl = TRUE))))

checks <- c(
  citations_resolved = length(unresolved) == 0,
  main_text = wc$main_words <= 1000,
  abstract = wc$abstract_words <= 250,
  only_table_1 = wc$tables <= 1,
  no_figures = wc$images == 0,
  title_names_data = grepl("\\bdata(set)?\\b", wc$title, ignore.case = TRUE)
)

source(file.path(paper, "_common.R"))
cat("\n", name, " (package version ", paper_version, ")\n", sep = "")
cat(sprintf("  main text  %4d / 1000 words\n", wc$main_words))
cat(sprintf("  abstract   %4d /  250 words\n", wc$abstract_words))
cat(sprintf("  tables %d (only Table 1 allowed), figures %d (none allowed)\n", wc$tables, wc$images))
for (s in names(wc$sections)) cat(sprintf("    %-32s %4d\n", s, wc$sections[[s]]))
if (version_doi_pending) cat("  NOTE: no version DOI for ", paper_version, " in paper/version-dois.csv; the concept DOI stands in\n", sep = "")
if (length(unresolved) > 0) cat("  Citation keys missing from references.bib: ", paste(unresolved, collapse = ", "), "\n", sep = "")
failed <- names(checks)[!checks]
if (length(failed) > 0) {
  cat("  FAILED: ", paste(failed, collapse = ", "), "\n", sep = "")
  quit(status = 1)
}
cat("  All checks passed. Output in paper/out/\n")
