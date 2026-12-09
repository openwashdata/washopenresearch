# Backfill the doi column for legacy washdev rows via Crossref (issue #20).
# The R washdev scraper collects doi for newly scraped rows, but 932 legacy
# washdev rows have none. ploswater has doi natively and is not touched here.
#
# Up to version 0.6.0 this script also matched the titles of the removed
# dataset uncnewsletter. That half is in the git history and in the tag
# v0.6.0.
#
# Run from the package root:
#   Rscript data-raw/backfill_dois.R
#
# Requires network access to api.crossref.org. Outputs a committed file that
# the build pipeline reads back in, so the backfill is reproducible and any
# ambiguous match is visible in git rather than hidden in a hand-edit:
#   data-raw/washdev-doi-backfill.csv       (paperid, doi)
# plus a review file for rows that did not match, for manual follow-up:
#   data-raw/washdev-doi-review.csv

# The backfill sheet is a frozen input of the build pipeline, and this
# script overwrites it. It takes its to-do list from data/washdev.rda, where
# the backfilled DOIs are already filled in, so a second run finds only the
# few rows still without a DOI and would replace the full sheet with matches
# for those alone.
backfill_sheet <- "data-raw/washdev-doi-backfill.csv"
if (file.exists(backfill_sheet) &&
    !identical(Sys.getenv("BACKFILL_DOIS_OVERWRITE"), "yes")) {
  stop(
    "The DOI backfill sheet exists and is a frozen input of the build. ",
    "Running this script again would overwrite it and keep matches for ",
    "the few rows still without a DOI only. ",
    "Set BACKFILL_DOIS_OVERWRITE=yes to do that anyway.",
    call. = FALSE
  )
}

library(dplyr)
library(stringr)
library(purrr)
library(readr)
library(rcrossref)

source("data-raw/client.R")
# Crossref's polite pool wants a contact in the request; rcrossref sends it
options(crossref_email = client_contact())

# Normalise a title for matching: lowercase, strip punctuation and whitespace.
# Crossref and the scraper differ on punctuation, casing, and trailing spaces,
# so comparison is on this reduced form, not the display title.
norm_title <- function(x) {
  x |>
    str_to_lower() |>
    str_replace_all("&", " and ") |>
    str_replace_all("[^a-z0-9]+", " ") |>
    str_squish()
}

# --- washdev: match by volume + issue + normalised title --------------------
# The journal has two ISSNs over its history (2043-9083, 2408-9362); query both
# and union. One paginated fetch per ISSN, then a local join.

message("Fetching washdev works from Crossref ...")
washdev_issns <- c("2043-9083", "2408-9362")

fetch_journal <- function(issn) {
  out <- tryCatch(
    cr_journals(issn = issn, works = TRUE, cursor = "*",
                cursor_max = 5000, limit = 1000),
    error = function(e) {
      warning("Crossref fetch failed for ", issn, ": ", conditionMessage(e))
      NULL
    }
  )
  works <- pluck(out, "data")
  if (is.null(works) || nrow(works) == 0) return(NULL)
  works |>
    filter(!is.na(volume), !is.na(issue), !is.na(title)) |>
    transmute(
      cr_doi = str_to_lower(doi),
      volume = suppressWarnings(as.integer(volume)),
      issue = str_extract(issue, "^[0-9]+") |> as.integer(),
      title_key = norm_title(title)
    )
}

cr_washdev <- map_dfr(washdev_issns, fetch_journal) |>
  filter(str_detect(cr_doi, "10\\.2166/washdev")) |>
  distinct(volume, issue, title_key, .keep_all = TRUE)

message("  ", nrow(cr_washdev), " washdev works with volume+issue+title from Crossref")

load("data/washdev.rda")
washdev_todo <- washdev |>
  filter(is.na(doi)) |>
  transmute(paperid, volume, issue = as.integer(issue),
            title_key = norm_title(title))

washdev_matched <- washdev_todo |>
  left_join(cr_washdev, by = c("volume", "issue", "title_key")) |>
  select(paperid, doi = cr_doi)

washdev_backfill <- washdev_matched |> filter(!is.na(doi))
washdev_review <- washdev |>
  semi_join(washdev_matched |> filter(is.na(doi)), by = "paperid") |>
  select(paperid, volume, issue, title)

write_csv(washdev_backfill, "data-raw/washdev-doi-backfill.csv")
write_csv(washdev_review, "data-raw/washdev-doi-review.csv")
message("washdev: ", nrow(washdev_backfill), " matched, ",
        nrow(washdev_review), " left for review (data-raw/washdev-doi-review.csv)")
