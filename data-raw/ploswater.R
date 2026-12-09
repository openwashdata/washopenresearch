# Download article metadata for PLOS Water (issue #14).
#
# No scraping required: the PLOS search API (https://api.plos.org/search,
# Solr syntax) lists every article with volume, issue, dates, authors, and
# subject terms, and each article's full JATS XML is served at
# https://journals.plos.org/water/article/file?id=<DOI>&type=manuscript.
# The XML carries the data availability statement, supplementary material
# entries, affiliations, ORCIDs, and the correspondence author. Credentials
# inside a statement (access tokens in URLs, stated passwords) are removed.
# Author email addresses are not collected, and an address inside a
# statement is masked before the row is written.
#
# Notes:
# - PLOS Water has no author keywords in the XML for most articles; the
#   `keywords` column holds the API's subject terms instead.
# - Data availability statements are mandatory at PLOS, so `has_das` is
#   expected to be TRUE almost everywhere.
# - Multi-value columns are "; "-delimited, matching the format of the
#   published datasets (no list-columns, see #8).
# - All article types are downloaded; `article_type` lets the processing
#   step decide which to keep (opinion pieces rarely have data).
# - Fair use: the search API's published limit is 300 requests per hour,
#   and a full run needs about 5 search requests. The XML files come from
#   the journal site, whose robots.txt sets a Crawl-delay of 30 seconds,
#   so one XML request every 30 seconds; a monthly increment is a few
#   articles. Both hosts are checked against their robots.txt before the
#   first request, and every request identifies the project with the
#   version and the contact address from WASHOPENRESEARCH_CONTACT (see
#   data-raw/client.R).
#
# A run is incremental: it lists all articles, downloads the XML of those
# whose DOI is not in data-raw/ploswater.csv yet, and appends them. The
# snapshot holds one row per DOI.
#
# Run from the package root, or all sources with data-raw/update_sources.R:
#   Rscript data-raw/ploswater.R

# The pinned packages, unless a calling script loaded them already
if (!nzchar(Sys.getenv("RENV_PROJECT"))) renv::load(quiet = TRUE)

library(httr2)
library(xml2)
library(dplyr)
library(purrr)
library(stringr)
library(readr)
library(tibble)

# For the helpers that keep credentials out of the raw snapshot
source("data-raw/helpers.R")
# For reading and writing the snapshot as text
source("data-raw/scrape_plan.R")
# For the identification, the robots.txt check and the pacing
source("data-raw/client.R")
# store_xml(): every downloaded XML is kept on disk
source("data-raw/ploswater_xml.R")
# article_supp_nodes(), supp_node_file_type()
source("data-raw/pipeline/ploswater_fulltext.R")

SEARCH_URL <- "https://api.plos.org/search"
ARTICLE_XML_URL <- "https://journals.plos.org/water/article/file?id=%s&type=manuscript"
ARTICLE_URL <- "https://journals.plos.org/water/article?id=%s"
JOURNAL_NAME <- "PLOS Water"

# Known data repositories, used to label where DAS-linked data lives
REPO_PATTERNS <- c(
  "zenodo"          = "zenodo\\.org|10\\.5281/zenodo",
  "dryad"           = "datadryad|10\\.5061/dryad",
  "figshare"        = "figshare|10\\.6084/m9\\.figshare",
  "osf"             = "osf\\.io|10\\.17605/osf",
  "github"          = "github\\.com",
  "dataverse"       = "dataverse|10\\.7910/DVN",
  "mendeley data"   = "data\\.mendeley|10\\.17632/",
  "openicpsr/icpsr" = "icpsr",
  "dhs program"     = "dhsprogram\\.com",
  "world bank"      = "microdata\\.worldbank|data\\.worldbank",
  "ncbi/genbank"    = "ncbi\\.nlm\\.nih\\.gov|genbank",
  "pangaea"         = "pangaea\\.de",
  "hydroshare"      = "hydroshare\\.org"
)

# Search API ---------------------------------------------------------------

#' All PLOS Water articles from the search API, one row per article, with
#' the fields needed for the overview columns. The pages are requested in a
#' fixed order. Without a sort the API may return an article on two pages
#' and leave another one out.
fetch_article_list <- function(rows_per_page = 100, policy) {
  fields <- paste(
    c("id", "title_display", "volume", "issue", "publication_date",
      "author_display", "article_type", "subject"),
    collapse = ","
  )
  start <- 0
  docs <- list()
  repeat {
    resp <- request(SEARCH_URL) |>
      req_url_query(
        q = 'journal:"PLOS Water" AND doc_type:full',
        fl = fields,
        wt = "json",
        sort = "publication_date asc,id asc",
        rows = rows_per_page,
        start = start
      ) |>
      req_user_agent(client_user_agent()) |>
      req_perform() |>
      resp_body_json()
    docs <- c(docs, resp$response$docs)
    start <- start + rows_per_page
    if (start >= resp$response$numFound) break
    pause_for(policy)
  }
  message("Search API returned ", length(docs), " articles")
  map(docs, function(d) {
    tibble(
      doi = d$id,
      volume = d$volume %||% NA_integer_,
      issue = d$issue %||% NA_integer_,
      paper_url = sprintf(ARTICLE_URL, d$id),
      journal = JOURNAL_NAME,
      title = d$title_display %||% NA_character_,
      publication_date = str_sub(d$publication_date %||% NA_character_, 1, 10),
      published_year = as.integer(str_sub(d$publication_date, 1, 4)),
      article_type = d$article_type %||% NA_character_,
      keywords = paste(unique(unlist(d$subject)), collapse = "; ")
    )
  }) |>
    list_rbind() |>
    distinct(doi, .keep_all = TRUE)
}

# Article XML --------------------------------------------------------------

fetch_article_xml <- function(doi) {
  text <- request(sprintf(ARTICLE_XML_URL, doi)) |>
    req_user_agent(client_user_agent()) |>
    req_retry(max_tries = 3) |>
    req_perform() |>
    resp_body_string()
  # Kept on disk (not in git) for the scan of the full text
  store_xml(doi, text)
  read_xml(text)
}

# The supplementary files of the article itself, without the attachments of
# the peer review history, and their file types: see
# data-raw/pipeline/ploswater_fulltext.R.
parse_supp <- function(xml) {
  nodes <- article_supp_nodes(xml)
  hrefs <- xml_attr(nodes, "href")
  # xlink:href="info:doi/10.1371/journal.pwat.NNNNNNN.sNNN"; the stable
  # download URL is the article-file endpoint with type=supplementary
  supp_doi <- str_remove(hrefs, "^info:doi/")
  supp_url <- sprintf(
    "https://journals.plos.org/water/article/file?id=%s&type=supplementary",
    supp_doi
  )
  list(
    is_supp = length(nodes) > 0,
    num_supp = length(nodes),
    supp_file_type = if (length(nodes) == 0) NA_character_ else
      paste(map_chr(nodes, supp_node_file_type), collapse = "; "),
    supp_url = if (length(nodes) == 0) NA_character_ else
      paste(supp_url, collapse = "; ")
  )
}

#' Affiliation text for a contrib node, resolved through its aff xref.
contrib_affiliation <- function(xml, contrib) {
  rid <- xml_attr(xml_find_first(contrib, ".//xref[@ref-type='aff']"), "rid")
  if (is.na(rid)) return(NA_character_)
  aff <- xml_find_first(xml, sprintf("//aff[@id='%s']", rid))
  addr <- xml_find_first(aff, ".//addr-line")
  txt <- if (!inherits(addr, "xml_missing")) xml_text(addr) else xml_text(aff)
  str_trim(str_remove(txt, "^[0-9]+\\s*"))
}

contrib_fields <- function(xml, contrib) {
  if (is.null(contrib) || inherits(contrib, "xml_missing")) {
    return(list(
      name = NA_character_, affiliation = NA_character_,
      affiliation_country = NA_character_, orcid = NA_character_
    ))
  }
  given <- xml_text(xml_find_first(contrib, ".//name/given-names"))
  surname <- xml_text(xml_find_first(contrib, ".//name/surname"))
  name <- str_trim(paste(given, surname))
  aff <- contrib_affiliation(xml, contrib)
  country <- if (is.na(aff)) NA_character_ else last(str_split_1(aff, ",\\s*"))
  orcid <- xml_text(xml_find_first(
    contrib, ".//contrib-id[@contrib-id-type='orcid']"
  ))
  list(
    name = name, affiliation = aff,
    affiliation_country = str_trim(country), orcid = orcid
  )
}

parse_authors <- function(xml) {
  contribs <- xml_find_all(
    xml, "//contrib-group/contrib[@contrib-type='author']"
  )
  first <- contrib_fields(
    xml, if (length(contribs) > 0) contribs[[1]] else NULL
  )
  corresp_node <- xml_find_first(
    xml, "//contrib-group/contrib[@contrib-type='author'][@corresp='yes']"
  )
  corresp <- contrib_fields(xml, corresp_node)
  # The correspondence author's email address in the XML is not collected,
  # because the raw snapshot holds no structured author addresses.
  list(
    num_authors = length(contribs),
    first_author_name = first$name,
    first_author_affiliation = first$affiliation,
    first_author_affiliation_country = first$affiliation_country,
    first_author_orcid = first$orcid,
    correspondence_author_name = corresp$name,
    correspondence_author_affiliation = corresp$affiliation,
    correspondence_author_affiliation_country = corresp$affiliation_country,
    correspondence_author_orcid = corresp$orcid
  )
}

#' URLs and dataset DOIs mentioned in a data availability statement,
#' plus the names of recognized repositories they point to.
das_repositories <- function(das_node, das_text) {
  urls <- character()
  if (!inherits(das_node, "xml_missing")) {
    urls <- xml_attr(xml_find_all(das_node, ".//ext-link"), "href")
  }
  urls <- c(
    urls,
    str_extract_all(das_text, "https?://[^\\s,;)]+")[[1]],
    str_extract_all(das_text, "\\b10\\.\\d{4,}/[^\\s,;)]+")[[1]]
  )
  # A link target can carry an access token, which is dropped like in the
  # statement text
  urls <- unique(str_remove(strip_url_tokens(urls), "[.)]$"))
  repo_names <- names(REPO_PATTERNS)[map_lgl(
    REPO_PATTERNS,
    \(p) any(str_detect(str_to_lower(c(urls, das_text)), p))
  )]
  list(
    das_repo_url = if (length(urls) == 0) NA_character_ else
      paste(urls, collapse = "; "),
    das_repo_name = if (length(repo_names) == 0) NA_character_ else
      paste(repo_names, collapse = "; ")
  )
}

parse_das <- function(xml) {
  node <- xml_find_first(xml, "//custom-meta[@id='data-availability']/meta-value")
  # A few statements link a restricted record through an access token or
  # state a password. Credentials do not enter the raw snapshot. The plain
  # record URL and the rest of the sentence stay.
  das_text <- if (inherits(node, "xml_missing")) NA_character_ else
    # Credentials, addresses and phone numbers inside the statement never
    # reach the snapshot
    redact_phone_numbers(
      redact_inline_emails(remove_credentials(str_squish(xml_text(node))))
    )
  c(
    list(has_das = !is.na(das_text), das = das_text),
    das_repositories(node, if (is.na(das_text)) "" else das_text)
  )
}

parse_article_xml <- function(xml) {
  as_tibble(c(parse_supp(xml), parse_authors(xml), parse_das(xml)))
}

# Main ---------------------------------------------------------------------

#' Download the articles that are not in the snapshot yet and append them
#' to data-raw/ploswater.csv, so an interrupted run resumes where it
#' stopped. The CSV is checkpointed every 25 articles.
#'
#' The snapshot is read as text and written back with the new rows appended,
#' so the rows already in it are not re-formatted. Read with guessed column
#' types, the publication date came back as a date and could not be combined
#' with the new rows.
#'
#' Returns list(snapshot, failed), invisibly. `failed` are the DOIs whose
#' XML could not be downloaded. The next run tries them again.
download_ploswater <- function(raw_path = "data-raw/ploswater.csv") {
  # The identification fails early when the contact address is unset
  client_user_agent()
  search_policy <- host_policy("api.plos.org", "/search")
  article_policy <- host_policy("journals.plos.org", "/water/article/file")
  overview <- fetch_article_list(policy = search_policy)
  snapshot <- if (file.exists(raw_path)) read_snapshot(raw_path)
  todo <- overview |> filter(!doi %in% snapshot$doi)
  message(nrow(todo), " articles to download, ", nrow(overview) - nrow(todo),
          " already present")
  failed <- character()
  batch <- list()
  for (i in seq_len(nrow(todo))) {
    row <- todo[i, ]
    metadata <- tryCatch(
      parse_article_xml(fetch_article_xml(row$doi)),
      error = function(e) {
        warning("Failed for ", row$doi, ": ", conditionMessage(e), call. = FALSE)
        NULL
      }
    )
    if (is.null(metadata)) {
      failed <- c(failed, row$doi)
    } else {
      batch <- c(batch, list(as_snapshot_text(bind_cols(row, metadata))))
    }
    if ((i %% 25 == 0 || i == nrow(todo)) && length(batch) > 0) {
      new_rows <- list_rbind(batch)
      batch <- list()
      if (!is.null(snapshot) && !setequal(names(new_rows), names(snapshot))) {
        stop("The downloaded columns differ from the columns of ", raw_path,
             call. = FALSE)
      }
      # One row per DOI, whatever the search returned
      snapshot <- bind_rows(snapshot, new_rows) |> distinct(doi, .keep_all = TRUE)
      write_snapshot(snapshot, raw_path)
      message("  ", i, "/", nrow(todo), " articles done")
    }
    pause_for(article_policy)
  }
  if (length(failed) > 0) {
    message("!! ", length(failed), " articles could not be downloaded: ",
            paste(failed, collapse = ", "), ". The next run tries them again.")
  }
  invisible(list(snapshot = snapshot, failed = failed))
}

if (sys.nframe() == 0 && !interactive()) {
  result <- download_ploswater()
  # An incomplete run is a failed run for the caller (update_sources.R)
  if (length(result$failed) > 0) quit(status = 1)
}
