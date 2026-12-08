# Keep the article XML of PLOS Water on disk.
#
# data-raw/ploswater.R reads the JATS XML of each article, parses it and
# discards it. This script fetches the XML of every article in
# data-raw/ploswater.csv that is not on disk yet and keeps it under
# data-raw/ploswater-xml/ (not in git; PLOS publishes under CC BY), so that
# later questions on the full text need no further request. Each file is
# listed in data-raw/ploswater-xml/manifest.csv with the time of the request
# and its sha256 checksum.
#
# Fair use as in data-raw/ploswater.R: the robots.txt of journals.plos.org
# is checked before the first request and sets one request every 30
# seconds; every request identifies the project (see data-raw/client.R).
#
# A request that fails on the network side (no connection, the machine was
# asleep) waits a minute and is tried again, up to five times. The run
# stops when three articles in a row give no XML: that is the sign of a
# block, and the run does not go on against it. A run can be started again.
#
# data-raw/ploswater.R keeps the XML of every article it downloads from now
# on (store_xml()), so this script only fills what is missing: the articles
# downloaded before that, or a folder that was lost.
#
# Run from the package root: Rscript data-raw/ploswater_xml.R

library(httr2)
library(xml2)

source("data-raw/client.R")

XML_PATH <- "/water/article/file"
XML_URL <- "https://journals.plos.org/water/article/file?id=%s&type=manuscript"
XML_DIR <- "data-raw/ploswater-xml"
STOP_AFTER <- 3

xml_file <- function(doi) file.path(XML_DIR, paste0(sub("^.*/", "", doi), ".xml"))

# Write the XML of one article to disk and list it in the manifest. An
# article fetched again replaces its file and gets a new manifest row.
store_xml <- function(doi, text, dir = XML_DIR) {
  dir.create(dir, showWarnings = FALSE)
  path <- file.path(dir, basename(xml_file(doi)))
  writeLines(text, path, useBytes = TRUE)
  manifest <- file.path(dir, "manifest.csv")
  readr::write_csv(
    data.frame(
      doi = doi, file = basename(path),
      fetched_at = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
      sha256 = unname(tools::sha256sum(path))
    ),
    manifest, append = file.exists(manifest)
  )
  invisible(path)
}

fetch_xml_text <- function(doi, tries = 5) {
  for (attempt in seq_len(tries)) {
    response <- tryCatch(
      request(sprintf(XML_URL, doi)) |>
        req_user_agent(client_user_agent()) |>
        req_error(is_error = function(resp) FALSE) |>
        req_timeout(60) |>
        req_perform(),
      error = function(e) NULL
    )
    if (!is.null(response)) {
      if (resp_status(response) != 200) return(NULL)
      text <- resp_body_string(response)
      ok <- tryCatch(xml_name(read_xml(text)) == "article", error = function(e) FALSE)
      return(if (ok) text else NULL)
    }
    message("  no connection for ", doi, ", waiting 60 s (", attempt, " of ", tries, ")")
    Sys.sleep(60)
  }
  NULL
}

keep_xml <- function(raw_path = "data-raw/ploswater.csv") {
  client_user_agent()
  policy <- host_policy("journals.plos.org", XML_PATH)
  dois <- readr::read_csv(raw_path, col_types = readr::cols(.default = "c"))$doi
  todo <- dois[!file.exists(xml_file(dois))]
  message(length(todo), " articles to fetch, ", length(dois) - length(todo), " already on disk")
  bad_in_a_row <- 0
  for (i in seq_along(todo)) {
    text <- fetch_xml_text(todo[i])
    if (is.null(text)) {
      bad_in_a_row <- bad_in_a_row + 1
      message("  no XML for ", todo[i])
      if (bad_in_a_row >= STOP_AFTER) {
        stop(STOP_AFTER, " articles in a row gave no XML. The run stops.", call. = FALSE)
      }
    } else {
      bad_in_a_row <- 0
      store_xml(todo[i], text)
    }
    if (i %% 20 == 0) message(i, " of ", length(todo), " done")
    if (i < length(todo)) pause_for(policy)
  }
  message("Done: ", length(todo), " articles visited.")
  invisible(XML_DIR)
}

if (sys.nframe() == 0) {
  keep_xml()
}
