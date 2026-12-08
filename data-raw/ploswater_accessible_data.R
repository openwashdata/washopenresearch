# The "Accessible Data" link of PLOS Water article pages (#99).
#
# Some PLOS Water articles show a button "Accessible Data: See the data" on
# the article page. The link behind it sits in the plain HTML of the page,
# in one attribute:
#   <div id="nav-data-linking" data-data-url="https://doi.org/10.5281/...">
# An article without the button has the same element with an empty value.
# The article XML that data-raw/ploswater.R reads does not carry the link.
#
# This script reads the article page of every article in
# data-raw/ploswater.csv that is not in the snapshot yet, and appends one
# row per article to data-raw/ploswater-accessible-data.csv:
#   doi, fetched_at (UTC), http_status, has_element, accessible_data_url
# `has_element` tells a page without the button (element present, value
# empty) from a page that did not load as expected (element missing).
#
# Fair use: the robots.txt of journals.plos.org allows article pages and
# sets a Crawl-delay of 30 seconds, so one request every 30 seconds. The
# host is checked against its robots.txt before the first request, and
# every request identifies the project with the version and the contact
# address from WASHOPENRESEARCH_CONTACT (see data-raw/client.R).
#
# The run stops when three pages in a row do not answer with status 200 or
# lack the element: that is the sign of a block or of a changed page, and
# the run does not go on against it. A run can be started again; it goes on
# with the articles that have no row yet.
#
# Run from the package root: Rscript data-raw/ploswater_accessible_data.R

library(httr2)
library(xml2)

source("data-raw/client.R")

ARTICLE_PAGE_PATH <- "/water/article"
ARTICLE_PAGE_URL <- "https://journals.plos.org/water/article?id=%s"
SNAPSHOT <- "data-raw/ploswater-accessible-data.csv"
STOP_AFTER <- 3

# The value of the attribute, and whether the element is on the page.
parse_accessible_data <- function(html) {
  node <- xml_find_first(read_html(html), "//*[@id='nav-data-linking']")
  if (inherits(node, "xml_missing")) {
    return(list(has_element = FALSE, url = NA_character_))
  }
  url <- trimws(xml_attr(node, "data-data-url"))
  list(has_element = TRUE, url = if (is.na(url) || !nzchar(url)) NA_character_ else url)
}

fetch_accessible_data <- function(doi) {
  response <- request(sprintf(ARTICLE_PAGE_URL, doi)) |>
    req_user_agent(client_user_agent()) |>
    req_error(is_error = function(resp) FALSE) |>
    req_timeout(60) |>
    req_perform()
  status <- resp_status(response)
  parsed <- if (status == 200) {
    parse_accessible_data(resp_body_string(response))
  } else {
    list(has_element = FALSE, url = NA_character_)
  }
  data.frame(
    doi = doi,
    fetched_at = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
    http_status = status,
    has_element = parsed$has_element,
    accessible_data_url = parsed$url
  )
}

capture_accessible_data <- function(raw_path = "data-raw/ploswater.csv",
                                    snapshot = SNAPSHOT) {
  # The identification fails early when the contact address is unset
  client_user_agent()
  policy <- host_policy("journals.plos.org", ARTICLE_PAGE_PATH)
  dois <- readr::read_csv(raw_path, col_types = readr::cols(.default = "c"))$doi
  done <- if (file.exists(snapshot)) {
    readr::read_csv(snapshot, col_types = readr::cols(.default = "c"))$doi
  } else {
    character()
  }
  todo <- setdiff(dois, done)
  message(length(todo), " article pages to read, ", length(done), " already present")
  bad_in_a_row <- 0
  for (i in seq_along(todo)) {
    row <- tryCatch(
      fetch_accessible_data(todo[i]),
      error = function(e) {
        message("  request failed for ", todo[i], ": ", conditionMessage(e))
        NULL
      }
    )
    ok <- !is.null(row) && row$http_status == 200 && row$has_element
    if (ok) {
      bad_in_a_row <- 0
      readr::write_csv(row, snapshot, append = file.exists(snapshot), na = "")
    } else {
      bad_in_a_row <- bad_in_a_row + 1
      message(
        "  no usable page for ", todo[i],
        if (!is.null(row)) paste0(" (status ", row$http_status, ", element ", row$has_element, ")")
      )
      if (bad_in_a_row >= STOP_AFTER) {
        stop(
          STOP_AFTER, " pages in a row gave no usable answer. The run stops; ",
          "nothing was written for them. Check the site by hand before a new run.",
          call. = FALSE
        )
      }
    }
    if (i %% 20 == 0) message(i, " of ", length(todo), " read")
    if (i < length(todo)) pause_for(policy)
  }
  message("Done: ", length(todo), " pages visited.")
  invisible(snapshot)
}

if (sys.nframe() == 0) {
  capture_accessible_data()
}
