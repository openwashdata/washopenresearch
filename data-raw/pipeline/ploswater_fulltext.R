# What is read from the full text of a PLOS Water article (JATS XML): the
# supplementary files of the article itself, and the evidence that analysis
# code is shared. Used by the scraper (data-raw/ploswater.R) and by the scan
# of the kept XML (data-raw/ploswater_fulltext.R). Pure functions, tested
# without network in data-raw/tests/.

# The supplementary files of the article itself. The XML also lists the
# attachments of the published peer review history (reviewer comments,
# responses to reviewers) as supplementary material, inside <sub-article>
# elements. They are no supplementary files of the article.
article_supp_nodes <- function(xml) {
  xml2::xml_find_all(xml, "//supplementary-material[not(ancestor::sub-article)]")
}

# The file type of one supplementary file. PLOS closes each caption with
# the type in brackets, "(XLSX)". A bracket earlier in the caption, such as
# "(blue)", is no file type, so only the closing one counts. Without it,
# the last part of the mimetype is used.
caption_file_type <- function(caption, mimetype = NA_character_) {
  marker <- stringr::str_match(
    stringr::str_squish(caption), "\\(([A-Za-z0-9]+)\\)\\s*$"
  )[, 2]
  if (!is.na(marker)) return(tolower(marker))
  if (is.na(mimetype)) NA_character_ else basename(mimetype)
}

supp_node_file_type <- function(node) {
  caption <- paste(
    xml2::xml_text(xml2::xml_find_all(node, ".//caption//p")), collapse = " "
  )
  caption_file_type(caption, xml2::xml_attr(node, "mimetype"))
}

# Evidence of shared code ---------------------------------------------------

# Platforms that host code. A link to one of them is evidence of shared
# code wherever it stands in the article. Zenodo, OSF and other archives
# hold data and code alike and are no evidence by the link alone.
code_host_pattern <- function() {
  "(github\\.com|gitlab\\.com|bitbucket\\.org|codeocean\\.com|codeberg\\.org|sourceforge\\.net)/[^\\s\"<>)\\],;]+"
}

# Words that name code as a thing that is shared.
code_word_pattern <- function() {
  "\\b(source code|analysis code|model code|code|codes|script|scripts|syntax|do[- ]files?|notebooks?|r markdown|rmarkdown|jupyter)\\b"
}

# File types of supplementary files that are code.
code_file_types <- function() {
  c("r", "rmd", "qmd", "py", "ipynb", "do", "sas", "sps", "m", "jl", "sql", "sh")
}

# Links to code hosting platforms in a text, without scheme, in lower case.
code_host_links <- function(text) {
  links <- stringr::str_extract_all(tolower(text), code_host_pattern())[[1]]
  unique(sub("[.]+$", "", sub("\\.git$", "", links)))
}

# Sentences that say where code is, or that it is available: a code word
# together with a word of availability or a link.
code_sentences <- function(text) {
  sentences <- unlist(stringr::str_split(text, "(?<=[.!?])\\s+(?=[A-Z])"))
  lower <- tolower(sentences)
  has_code <- stringr::str_detect(lower, code_word_pattern())
  has_place <- stringr::str_detect(
    lower,
    "availab|accessib|deposit|archiv|repositor|provided|shared|upon request|on request|supporting information|supplement|https?://|10\\.\\d{4,}/|github|zenodo|osf"
  )
  # "barcode", "QR code", "postal code", "building code", "genetic code"
  # and coding of interviews are not analysis code
  other <- stringr::str_detect(
    lower,
    "(bar|qr|zip|postal|post|country|building|plumbing|genetic|colou?r|ethic\\w*|penal|civil|icd|area|accession)[- ]?codes?\\b|\\bcode of (conduct|practice|ethics)|\\bcodes? (were|was) (assigned|developed|generated|applied|grouped)|\\bcoded\\b"
  )
  stringr::str_squish(sentences[has_code & has_place & !other])
}

# The levels of code_type, from the most open place to none. A statement
# that names several places has the level of the most open one, as for
# das_type.
code_type_levels <- function() {
  c("in repository with DOI", "on hosting platform", "in supplement",
    "on request", "nothing stated")
}

# The place a sentence about code names: its level and its link.
# - a DOI, or an archive that gives one (Zenodo, OSF, figshare, Dryad,
#   Dataverse, Code Ocean, Mendeley Data, HydroShare): in repository with DOI
# - a code hosting platform: on hosting platform
# - the supporting information: in supplement
# - a request to the authors: on request
code_place <- function(sentence) {
  lower <- tolower(sentence)
  url <- stringr::str_extract(
    sentence, "https?://[^\\s\"<>)\\],;]+|\\b10\\.\\d{4,9}/[^\\s\"<>)\\],;]+"
  )
  url <- sub("[.]+$", "", url)
  archive <- "zenodo|osf\\.io|open science framework|\\bosf\\b|figshare|dryad|dataverse|codeocean|code ocean|mendeley data|hydroshare|\\b10\\.\\d{4,9}/"
  host <- "github|gitlab|bitbucket|codeberg|sourceforge"
  level <- if (grepl(archive, lower, perl = TRUE)) {
    "in repository with DOI"
  } else if (grepl(host, lower)) {
    "on hosting platform"
  } else if (grepl("supporting information|supplement|\\bs\\d+ (file|text|code|appendix|data)", lower)) {
    "in supplement"
  } else if (grepl("request", lower)) {
    "on request"
  } else {
    NA_character_
  }
  # The link must belong to the level: a sentence on a repository keeps
  # its repository link, not another link of the same sentence
  if (!is.na(level) && !is.na(url)) {
    wanted <- switch(level,
      "in repository with DOI" = archive, "on hosting platform" = host, NA
    )
    urls <- stringr::str_extract_all(
      sentence, "https?://[^\\s\"<>)\\],;]+|\\b10\\.\\d{4,9}/[^\\s\"<>)\\],;]+"
    )[[1]]
    hit <- if (is.na(wanted)) character() else
      urls[grepl(sub("\\|open science framework|\\|\\\\bosf\\\\b|\\|code ocean|\\|mendeley data", "", wanted), tolower(urls), perl = TRUE)]
    url <- if (length(hit) > 0) sub("[.]+$", "", hit[[1]]) else NA_character_
  }
  list(level = level, url = if (is.na(level)) NA_character_ else url)
}

# The level, link and source for one article, from its sentences about
# code in the statement and in the text and from its supplementary files.
classify_code <- function(das_sentences, text_sentences, supp_code_files = 0L) {
  rank <- function(level) match(level, code_type_levels())
  places <- function(sentences) {
    found <- lapply(sentences, code_place)
    found[!vapply(found, function(p) is.na(p$level), logical(1))]
  }
  in_das <- places(das_sentences)
  in_text <- places(text_sentences)
  if (supp_code_files > 0) {
    in_text <- c(in_text, list(list(level = "in supplement", url = NA_character_)))
  }
  all <- c(in_das, in_text)
  if (length(all) == 0) {
    return(list(code_type = "nothing stated", code_url = NA_character_,
                code_source = NA_character_))
  }
  ranks <- vapply(all, function(p) rank(p$level), numeric(1))
  best <- all[[which.min(ranks)]]
  list(
    code_type = best$level,
    code_url = best$url,
    code_source = if (length(in_das) > 0 && length(in_text) > 0) "both" else
      if (length(in_das) > 0) "statement" else "text"
  )
}

# One row for one article: the proposed level, link and source, and the
# evidence behind them for the reviewer.
scan_article <- function(xml) {
  das <- xml2::xml_text(xml2::xml_find_first(
    xml, "//custom-meta[@id='data-availability']/meta-value"
  ))
  body_nodes <- xml2::xml_find_all(
    xml, "/article/body//p[not(ancestor::supplementary-material)] | /article/back//p[not(ancestor::ref-list)]"
  )
  body <- paste(xml2::xml_text(body_nodes), collapse = " ")
  supp_types <- vapply(article_supp_nodes(xml), supp_node_file_type, character(1))
  in_das <- code_sentences(dplyr::coalesce(das, ""))
  in_body <- code_sentences(body)
  supp_code <- sum(supp_types %in% code_file_types())
  proposed <- classify_code(in_das, in_body, supp_code)
  join <- function(x, sep = "; ") if (length(x) == 0) NA_character_ else paste(x, collapse = sep)
  tibble::tibble(
    doi = xml2::xml_text(xml2::xml_find_first(
      xml, "/article/front/article-meta/article-id[@pub-id-type='doi']"
    )),
    code_type = proposed$code_type,
    code_url = proposed$code_url,
    code_source = proposed$code_source,
    supp_code_files = supp_code,
    # Links to code hosting platforms anywhere in the article. Outside a
    # sentence about the authors' own code they are tools the authors
    # used, so they do not set the level; they are shown to the reviewer.
    code_host_links = join(code_host_links(paste(c(das, body), collapse = " "))),
    statement_sentences = join(substr(in_das, 1, 400), " || "),
    text_sentences = join(substr(utils::head(in_body, 5), 1, 400), " || ")
  )
}
