# Remove phone and fax numbers from the raw snapshots.
#
# Run from the package root:
#   Rscript data-raw/remove_contact_details.R
#
# The raw snapshots were scraped before the scrapers removed the contact
# details an article page prints after an affiliation. This script applies
# the same two functions the scrapers now call, strip_affiliation_contact()
# and redact_phone_numbers(), to the snapshots that exist. It changes the
# four affiliation columns and the statement, and nothing else: a snapshot
# is read as text and written back, and a snapshot without contact details
# comes out byte for byte as it was. Running it again changes nothing.

renv::load(quiet = TRUE)

source("data-raw/helpers.R")

snapshots <- c("washdev", "ws", "jwh", "aqua", "ploswater")

affiliation_columns <- c(
  "first_author_affiliation", "first_author_affiliation_country",
  "correspondence_author_affiliation",
  "correspondence_author_affiliation_country"
)

# Clean one column and keep the empty cells empty: the snapshots are read
# without a missing value marker, so a value that was contact details only
# becomes an empty cell.
clean_column <- function(x, clean) {
  cleaned <- clean(x)
  dplyr::coalesce(cleaned, "")
}

for (name in snapshots) {
  path <- file.path("data-raw", paste0(name, ".csv"))
  raw <- readr::read_csv(
    path,
    col_types = readr::cols(.default = readr::col_character()),
    na = character(), name_repair = "minimal", progress = FALSE
  )
  cleaned <- raw |>
    dplyr::mutate(dplyr::across(
      dplyr::any_of(affiliation_columns),
      \(x) clean_column(x, strip_affiliation_contact)
    )) |>
    dplyr::mutate(dplyr::across(
      dplyr::any_of("das"), \(x) clean_column(x, redact_phone_numbers)
    ))
  changed <- sum(rowSums(cleaned != raw) > 0)
  if (changed > 0) {
    readr::write_csv(cleaned, path, na = "")
  }
  message(name, ".csv: ", changed, " rows changed")
}
