# Shared helpers for the data-raw processing scripts.
# Source from the package root, e.g. source("data-raw/helpers.R").

# Collapse a list-column into a "; "-delimited character column.
# list-columns break flat-file exports (issue #8), so multi-value fields are
# split into lists for cleaning, then collapsed before the data is saved.
collapse_list_col <- function(x) {
  purrr::map_chr(x, function(values) {
    values <- trimws(values[!is.na(values)])
    values <- values[values != ""]
    if (length(values) == 0) NA_character_ else paste(values, collapse = "; ")
  })
}

# Standardise free-text country names to United Nations English names.
# Non-matches become NA and are handled by a committed decision sheet
# (see apply_decisions() in data-raw/pipeline/), not by hard-coded ID vectors.
# The lookup's messages about unmatched names are silenced: every unmatched
# affiliation is listed in the dataset's country review sheet.
#
# A value the lookup does not know gets two more tries, in this order, and
# a value the lookup knows is never touched by them:
# 1. with typographic apostrophes written as the plain one ("People\u2019s"
#    reads "People's"), because the lookup knows some names in one form only;
# 2. with the country taken from the end of the value, for an affiliation
#    whose last comma is missing ("Texas United States of America"). See
#    country_at_end().
to_un_country_name <- function(x) {
  result <- lookup_un_country_name(x)
  retry <- is.na(result) & !is.na(x)
  if (any(retry)) {
    plain <- plain_apostrophes(x[retry])
    found <- lookup_un_country_name(plain)
    found[is.na(found)] <- country_at_end(plain[is.na(found)])
    result[retry] <- found
  }
  result
}

# The lookup itself: exact matches only, NA for a name it does not know.
lookup_un_country_name <- function(x) {
  suppressMessages(
    countries::country_name(x, to = "UN_en", fuzzy_match = FALSE)
  )
}

# Typographic apostrophes and accents used as apostrophes, as the plain one.
plain_apostrophes <- function(x) {
  gsub("[\u2018\u2019\u02BC\u0060\u00B4]", "'", x)
}

# Words that tie a country name to what stands before it. A country name at
# the end of a value does not count when one of them precedes it: "New
# Mexico" is not Mexico, "University of Georgia" is not Georgia, and a
# misspelt "... and Northern Ireland" is not Ireland.
COUNTRY_NAME_JOINERS <- c(
  "and", "of", "the", "de", "del", "la", "new", "north", "northern", "south",
  "southern", "east", "eastern", "west", "western", "central", "saint", "st",
  "great", "republic", "democratic", "people's", "united", "federal",
  "islamic", "arab", "american", "british", "french", "dutch", "papua",
  "equatorial"
)

# The UN name of the country a value ends with, or NA. The longest run of
# words at the end of the value that the lookup knows wins, unless the word
# before it is one of COUNTRY_NAME_JOINERS. The value as a whole is not
# tried; to_un_country_name() has done that.
country_at_end <- function(x, max_words = 8) {
  out <- rep(NA_character_, length(x))
  words <- strsplit(trimws(x), "\\s+")
  for (i in seq_along(x)) {
    w <- words[[i]]
    n <- length(w)
    if (is.na(x[i]) || n < 2) next
    starts <- seq(max(2, n - max_words + 1), n)
    candidates <- vapply(starts, function(k) paste(w[k:n], collapse = " "), character(1))
    names_found <- lookup_un_country_name(candidates)
    before <- tolower(gsub("[.,;:()]", "", w[starts - 1]))
    usable <- !is.na(names_found) & !before %in% COUNTRY_NAME_JOINERS
    if (any(usable)) out[i] <- names_found[which(usable)[1]]
  }
  out
}

# Rewrite an expired Silverchair pre-signed CDN link to a stable DOI URL
# (issue #10). The CDN links (iwa.silverchair-cdn.com/...pdf?Expires=...&
# Signature=...) carry a January 2024 expiry, so they are dead for reusers,
# and the high-entropy Signature trips secret scanners. The article DOI is
# embedded in the path (e.g. .../10.2166_washdev.2011.015/...), so it is
# recovered mechanically with no re-collection. A non-Silverchair value is
# returned unchanged.
canonicalize_silverchair_url <- function(url) {
  is_cdn <- !is.na(url) & stringr::str_detect(url, "silverchair-cdn\\.com")
  doi_token <- stringr::str_match(
    url, "/(10\\.[0-9]+_[a-z0-9]+\\.[0-9]+\\.[0-9]+)/"
  )[, 2]
  doi <- stringr::str_replace(doi_token, "_", "/")
  ifelse(is_cdn & !is.na(doi), paste0("https://doi.org/", doi), url)
}

# Drop the signed query from a Silverchair CDN link and keep the file path.
# iwaponline.com serves supplementary files through pre-signed links
# (Expires, Signature, Key-Pair-Id) that stop working a few weeks after the
# page was loaded. The signature is a credential while it works and trips
# secret scanners afterwards, so it does not enter a raw snapshot. The path
# still names the file and carries the article DOI, which is all
# canonicalize_silverchair_url() needs. A non-Silverchair value is returned
# unchanged.
strip_silverchair_signature <- function(url) {
  is_cdn <- !is.na(url) & stringr::str_detect(url, "silverchair-cdn\\.com")
  ifelse(is_cdn, stringr::str_remove(url, "\\?.*$"), url)
}

# Repair invalid UTF-8 in character columns.
# A few cells in the raw IWA CSVs carry Mac Roman bytes (e.g. 0x90 for "ê" in
# "Inês"); openxlsx refuses to write them.
repair_encoding <- function(x) {
  if (!is.character(x)) return(x)
  bad <- !is.na(x) & !validUTF8(x)
  x[bad] <- iconv(x[bad], from = "macintosh", to = "UTF-8")
  x
}

# Unpack a Python list literal column written by the scraper.
# The scrapers store multi-value fields as "[]" or "['a', 'b']"; this turns
# them into list-columns, which collapse_list_col() later flattens for export.
unpack_list_literal <- function(x) {
  x <- dplyr::na_if(x, "[]")
  purrr::map(x, function(value) {
    stringr::str_extract_all(value, pattern = "(?<=')[^',]*?(?='\\s*)")[[1]]
  })
}

# Read a committed CSV with explicit column types, and refuse it when a cell
# does not parse instead of carrying on with a warning and a missing value.
read_strict_csv <- function(path, col_types) {
  data <- readr::read_csv(path, col_types = col_types, name_repair = "unique_quiet")
  problems <- readr::problems(data)
  if (nrow(problems) > 0) {
    stop(path, " does not parse cleanly (first problem in row ",
         problems$row[[1]], ", column ", problems$col[[1]], ").", call. = FALSE)
  }
  data
}

# Column types of the raw IWA snapshots.
# Never left to readr's guessing: the statement columns are empty for the
# early years of a journal, so a guess from the first rows types them as
# logical and silently drops every statement further down. That is how the
# 539 AQUA statements went missing in v0.4.0.
iwa_raw_col_types <- function() {
  readr::cols(
    paperid = readr::col_integer(),
    volume = readr::col_integer(),
    published_year = readr::col_integer(),
    is_supp = readr::col_logical(),
    num_supp = readr::col_integer(),
    num_authors = readr::col_integer(),
    has_das = readr::col_logical(),
    .default = readr::col_character()
  )
}

# Shared cleaning for the IWA journals scraped from iwaponline.com.
# washdev, ws, jwh and aqua come off the same scraper (data-raw/iwa_scraping.R)
# with the same 26-column schema, so the steps that do not depend on manual,
# per-journal decisions live here and build_iwa() in data-raw/pipeline/ calls
# this first. Steps that stay per-journal: the das_type regex mapping, the
# review files, and the decision sheets.
process_iwa_journal <- function(path) {
  data <- read_strict_csv(path, iwa_raw_col_types())

  data |>
    dplyr::mutate(dplyr::across(where(is.character), repair_encoding)) |>
    dplyr::rename(paper_url = url) |>
    dplyr::mutate(url_source = "iwaponline.com") |>
    dplyr::mutate(
      first_author_affiliation_country =
        clean_iwa_country(first_author_affiliation_country),
      correspondence_author_affiliation_country =
        clean_iwa_country(correspondence_author_affiliation_country)
    ) |>
    dplyr::mutate(
      supp_url = unpack_list_literal(supp_url),
      supp_url = purrr::map(supp_url, function(x) unique(canonicalize_silverchair_url(x))),
      keywords = unpack_list_literal(keywords),
      das_repo_url = as.list(das_repo_url)
    )
}

# Standardise the free-text affiliation country strings the IWA pages carry.
# The scraped values trail e-mail addresses and inconsistent country spellings,
# so the known patterns are rewritten before the UN name lookup; anything the
# lookup cannot resolve becomes NA and is listed in the per-journal review file.
clean_iwa_country <- function(x) {
  x |>
    stringr::str_replace("\\s+E-mail.*", "") |>
    stringr::str_replace("Canada .*", "Canada") |>
    stringr::str_replace(
      "USA?|U\\.S\\.A|((GA|MI|FL|CA).*)|(United States)",
      "United States of America"
    ) |>
    to_un_country_name()
}

# Redact email addresses embedded in free-text fields.
# Dropping the structured email columns still leaves addresses inside the
# statements authors wrote, for example "data are available on request from"
# followed by an address. These are fewer but just as contactable, so the
# local part is masked and the domain kept, which preserves the sense of the
# statement while removing the address.
redact_inline_emails <- function(x) {
  if (!is.character(x)) return(x)
  stringr::str_replace_all(
    x,
    "[a-zA-Z0-9._%+-]+@([a-zA-Z0-9.-]+\\.[a-zA-Z]{2,})",
    "[email removed]@\\1"
  )
}

# Strip access tokens from repository URLs.
# A few data availability statements carry a Zenodo pre-signed link of the form
# ...?token=<JWT>, which grants access to an otherwise restricted record. The
# token is a credential, so the whole parameter is dropped and the bare record
# URL kept; the same reasoning as the expired Silverchair signatures in #10.
strip_url_tokens <- function(x) {
  if (!is.character(x)) return(x)
  # A token, access_token or signature parameter with its value. The pattern
  # is assembled from parts so that this file holds no literal a secret
  # scanner reads as a credential assignment.
  # The value ends on a character other than a full stop, so that the stop
  # of a sentence ending on the URL stays.
  parameter <- paste0(
    "(token|access_token|signature)", "=",
    "[A-Za-z0-9._~+/=-]*[A-Za-z0-9_~+/=-]"
  )
  x |>
    # after another parameter
    stringr::str_replace_all(paste0("&", parameter), "") |>
    # first of several parameters
    stringr::str_replace_all(paste0("\\?", parameter, "&"), "?") |>
    # the only parameter
    stringr::str_replace_all(paste0("\\?", parameter), "")
}

# Remove passwords that authors wrote into a statement, for example the login
# of an FTP site or the extraction code of a file share. The published article
# states them for its readers; the package does not pass credentials on. The
# rest of the sentence stays, with a marker where the password was.
redact_stated_passwords <- function(x) {
  if (!is.character(x)) return(x)
  stringr::str_replace_all(
    x,
    stringr::regex("(password|passcode)\\s*[:=]\\s*[^\\s),;]+", ignore_case = TRUE),
    "\\1 [removed]"
  )
}

# Remove the credentials an author wrote into a statement: access tokens in
# URLs and stated passwords. The scrapers apply this before a statement
# enters a raw snapshot, and the build applies it again to every text column.
remove_credentials <- function(x) {
  redact_stated_passwords(strip_url_tokens(x))
}

# Cut the contact details an article page prints after an affiliation.
# Older articles of the IWA journals end the affiliation with the phone and
# fax number of the author and a label for the email address, for example
# "..., South Africa Tel.: +27 ... Fax: +27 ... E-mail:". Everything from the
# first such label to the end of the value goes, and so does a phone number
# that stands without a label. The label needs its colon, so that a place
# name such as Tel-Aviv stays. A value that held
# nothing but contact details becomes NA.
strip_affiliation_contact <- function(x) {
  if (!is.character(x)) return(x)
  label <- stringr::regex(
    paste0(
      "\\s*[(\\[]?\\s*(corresponding author[;:,]?\\s*)?[(]?",
      "(\\b(tel(ephone)?|phone(/fax)?|fax|mobile)|e-?mails?)\\b\\.?\\s*:.*$"
    ),
    ignore_case = TRUE, dotall = TRUE
  )
  # a number without a label: international with a plus sign or 00, or North
  # American, as 555-555-5555 or (555) 555-5555
  number <- paste0(
    "([(]?(\\+|\\b00)[0-9]{1,3}[)]?[ -]?[(]?[0-9][0-9 ()-]{6,}[0-9]",
    "|\\b(0?1-)?[0-9]{3}-[0-9]{3}-[0-9]{4}\\b",
    "|\\([0-9]{3}\\) ?[0-9]{3}-[0-9]{4})"
  )
  has_contact <- !is.na(x) &
    (stringr::str_detect(x, label) | stringr::str_detect(x, number))
  cleaned <- x[has_contact] |>
    stringr::str_remove(label) |>
    stringr::str_remove_all(paste0(",?\\s*", number)) |>
    # what the cut leaves at the end: spaces, commas, an opening bracket
    stringr::str_remove("[\\s,;(\\[\u2013-]+$")
  x[has_contact] <- dplyr::na_if(cleaned, "")
  x
}

# Mask phone and fax numbers inside a statement. A few data availability
# statements give the number of an ethics committee or a data custodian. The
# sentence stays and the number is replaced by a marker, as an email address
# is. Three forms occur: an international number with a plus sign, a number
# after a label (Tel, Phone, Fax), and a North American number with the
# area code in brackets.
redact_phone_numbers <- function(x) {
  if (!is.character(x)) return(x)
  marker <- "[phone removed]"
  digits <- "[0-9(][0-9 ()-]{6,}[0-9]"
  x |>
    stringr::str_replace_all(
      "[(]?\\+[0-9]{1,3}[)]?[ -]?[(]?[0-9][0-9 ()-]{5,}[0-9]", marker
    ) |>
    stringr::str_replace_all(
      stringr::regex(
        paste0("\\b((tel(ephone)?|phone|fax|mobile)\\b[a-z ./]*:\\s*)", digits,
               "( \\(ext\\. [0-9]+\\))?"),
        ignore_case = TRUE
      ),
      paste0("\\1", marker)
    ) |>
    stringr::str_replace_all("\\([0-9]{3}\\) ?[0-9]{3}-[0-9]{4}", marker)
}

# Keep phone and fax numbers out of a dataset: the tail of contact details
# in the affiliation columns is cut, and numbers inside a statement are
# masked. The scrapers apply the same two functions before a value enters a
# raw snapshot, and the build applies them again.
remove_contact_details <- function(data) {
  data |>
    dplyr::mutate(dplyr::across(
      dplyr::any_of(c(
        "first_author_affiliation", "correspondence_author_affiliation"
      )),
      strip_affiliation_contact
    )) |>
    dplyr::mutate(dplyr::across(dplyr::any_of("das"), redact_phone_numbers))
}

# Keep author email addresses and credentials out of a dataset before it is
# exported. The addresses are personal data and earn nothing analytically: the
# research questions use author country, das_type, keywords and supplementary
# counts. A published CC BY table of corresponding author addresses is a
# ready-made mailing list.
# Since 0.5.0 the raw snapshots have no email columns and the scrapers do not
# collect them, so dropping the columns only matters for a snapshot from an
# earlier commit. The text is still cleaned on every build. Addresses inside
# a statement are masked, and access tokens in URLs and passwords stated in a
# statement are removed.
drop_author_emails <- function(data) {
  data |>
    dplyr::select(-dplyr::any_of(c(
      "first_author_email", "correspondence_author_email"
    ))) |>
    dplyr::mutate(dplyr::across(where(is.character), redact_inline_emails)) |>
    dplyr::mutate(dplyr::across(where(is.character), remove_credentials))
}
