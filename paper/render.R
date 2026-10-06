# Render one version of the JeSLIB Data in Action paper and check it against
# the journal's limits.
#
#   Rscript paper/render.R paper/drafts/v1.qmd
#   Rscript paper/render.R vignettes/articles/jeslib-data-paper.qmd
#
# Writes paper/out/<name>.docx (styled with the JeSLIB template) and
# paper/out/<name>.html, refreshes paper/references.bib from the Zotero
# collection when Zotero is running, and reports:
# - words of the main text (limit 1,000) and of the abstract (limit 250),
# - tables (only Table 1 is allowed) and figures (none are allowed),
# - whether the title contains "data" or "dataset",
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
render("docx", "docx", c("-M", paste0("reference-doc=", file.path(paper, "jeslib-template.docx"))))
render("html", "html", c("-M", "embed-resources=true"))

# Check the rendered Word file, which is what the journal receives.
docx <- file.path(out_dir, paste0(name, ".docx"))
log <- system2(quarto, c("pandoc", shQuote(docx), "-t", "plain", "-o", "/dev/null",
                         "-L", shQuote(file.path(paper, "wordcount.lua"))),
               stdout = TRUE, stderr = TRUE)
line <- grep("^WORDCOUNT", log, value = TRUE)
if (length(line) != 1) stop("Word count failed:\n", paste(log, collapse = "\n"), call. = FALSE)
wc <- jsonlite::fromJSON(sub("^WORDCOUNT", "", line))

checks <- c(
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
failed <- names(checks)[!checks]
if (length(failed) > 0) {
  cat("  FAILED: ", paste(failed, collapse = ", "), "\n", sep = "")
  quit(status = 1)
}
cat("  All checks passed. Output in paper/out/\n")
