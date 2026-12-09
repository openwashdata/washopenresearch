# Build the ploswater dataset from the raw snapshot written by
# data-raw/ploswater.R. Multi-value columns arrive "; "-delimited already,
# so there is no list-column handling here.

# Column types of the raw snapshot.
ploswater_raw_col_types <- function() {
  readr::cols(
    volume = readr::col_integer(),
    # issue is text in every dataset: the IWA journals have combined
    # issues ("1-2") and supplements ("S1")
    issue = readr::col_character(),
    publication_date = readr::col_date(),
    published_year = readr::col_integer(),
    is_supp = readr::col_logical(),
    num_supp = readr::col_integer(),
    num_authors = readr::col_integer(),
    has_das = readr::col_logical(),
    .default = readr::col_character()
  )
}

# PLOS statements are free-form; these rules map them onto the das_type
# levels shared with the other datasets. Precedence: no data generated >
# online repository > in paper > on request > not shareable > online outside
# a repository. "Online repository" needs a data repository of the host
# list in the statement or its links (see classify_online_location()). A
# statement with any other link, or one that names GitHub as the place of
# the data, reaches "online outside a repository" only when no rule before
# it caught the statement. A statement no rule catches stays NA and is
# listed in the review sheet. A statement the rules cannot settle is decided
# by hand in the decision sheet data-raw/ploswater-das-fixes.csv, see
# apply_das_fixes().
classify_ploswater_das <- function(has_das, das, das_repo_url, repositories) {
  detect <- function(pattern) {
    stringr::str_detect(das, stringr::regex(pattern, ignore_case = TRUE))
  }
  location <- classify_online_location(das, das_repo_url, repositories)
  das_type <- dplyr::case_when(
    !has_das ~ NA_character_,
    detect("no (new )?data ?(sets)?( were| was| are| is)? (generated|created|produced|collected)|no data (are |is )?associated|did not (produce|generate|collect) (any )?data|no datasets") ~ "no data generated",
    location %in% "available in online repository" ~ "available in online repository",
    detect("supplementar[a-z]* (information|material|file|table|document)|supporting information|supplemental (information|material|file|table|document)|uploaded as supplementary|S\\d+ (Dataset|Table|File|Text)") ~ "in paper",
    detect("within (the|this) (paper|manuscript|article|publication)|in (the|this|its) (paper|manuscript|article|published article|publication)|part of the (submitted|summitted) (article|manuscript)|within the (submitted|summitted) manuscript|uploaded along(side)?( with)? (this )?(the )?submission") ~ "in paper",
    detect("upon (reasonable )?request|on request|by request|contact(ing)? the (corresponding )?author") ~ "on request",
    detect("cannot be (shared|made)|not (be )?(publicly )?(available|shared)|restrictions apply|third[- ]party") ~ "not shareable",
    !is.na(das_repo_url) ~ "available online outside a repository",
    detect("(available|deposited|accessible|archived|hosted|obtained|downloaded|found)[^.]{0,60}github") ~ "available online outside a repository",
    .default = NA_character_
  )
  das_type_factor(das_type)
}

# Apply the das_type decision sheet of PLOS Water, which is keyed on the
# DOI (columns doi, das_type, reason). See apply_das_fixes().
apply_ploswater_das_fixes <- function(data, das_fixes_file) {
  apply_das_fixes(data, read_doi_sheet(das_fixes_file, data), "doi", das_fixes_file)
}

# Build the dataset: the shared column layout, the das_type classification,
# the decisions of the das_type decision sheet and standardised countries.
build_ploswater <- function(raw_file, das_fixes_file, repositories_file,
                            accessible_data_file, code_scan_file,
                            code_fixes_file) {
  repositories <- read_data_repositories(repositories_file)
  data <- read_strict_csv(raw_file, ploswater_raw_col_types()) |>
    # Same column layout as the other datasets; PLOS has no site-specific
    # article number, so the DOI is the identifier.
    dplyr::mutate(paperid = doi, url_source = "journals.plos.org") |>
    dplyr::relocate(
      paperid, volume, issue, paper_url, journal, title, published_year,
      is_supp, num_supp, supp_file_type, supp_url, num_authors,
      dplyr::starts_with("first_author"),
      dplyr::starts_with("correspondence_author"),
      has_das, das, das_repo_url, das_repo_name, keywords,
      url_source, doi, article_type, publication_date
    ) |>
    dplyr::mutate(das_type = classify_ploswater_das(
      has_das, das, das_repo_url, repositories
    )) |>
    dplyr::relocate(das_type, .after = das) |>
    dplyr::mutate(
      supp_has_data_file = supp_has_data_file(is_supp, supp_file_type),
      .after = supp_url
    ) |>
    dplyr::mutate(
      first_author_affiliation_country =
        to_un_country_name(first_author_affiliation_country),
      correspondence_author_affiliation_country =
        to_un_country_name(correspondence_author_affiliation_country)
    ) |>
    drop_author_emails() |>
    remove_contact_details() |>
    add_accessible_data(accessible_data_file) |>
    add_code(code_scan_file, code_fixes_file)
  apply_ploswater_das_fixes(data, das_fixes_file)
}

# The "Accessible Data" link of the article pages (#99) ---------------------

# The snapshot written by data-raw/ploswater_accessible_data.R: one row per
# article page that was read, with the link of the button "Accessible Data"
# (empty when the page has no button). The build refuses a snapshot that
# lacks an article of `data`, repeats one, or holds a page that did not
# answer as expected: a missing link must mean "no button", never "not
# read".
read_accessible_data <- function(path, data) {
  snapshot <- read_strict_csv(
    path,
    readr::cols(
      http_status = readr::col_integer(),
      has_element = readr::col_logical(),
      .default = readr::col_character()
    )
  )
  repeated <- unique(snapshot$doi[duplicated(snapshot$doi)])
  if (length(repeated) > 0) {
    stop(path, " lists an article more than once: ",
         paste(repeated, collapse = ", "), call. = FALSE)
  }
  not_read <- setdiff(data$doi, snapshot$doi)
  if (length(not_read) > 0) {
    stop(path, " has no row for ", length(not_read), " article(s), first: ",
         not_read[[1]], ". Run data-raw/ploswater_accessible_data.R.",
         call. = FALSE)
  }
  unusable <- snapshot$doi[!(snapshot$http_status %in% 200L) |
                             !(snapshot$has_element %in% TRUE)]
  if (length(unusable) > 0) {
    stop(path, " holds pages that did not answer as expected: ",
         paste(unusable, collapse = ", "), call. = FALSE)
  }
  snapshot[c("doi", "accessible_data_url")]
}

# The DOI inside a link or a text, in lower case, or NA when there is none.
doi_in_text <- function(x) {
  doi <- stringr::str_extract(tolower(x), "10\\.\\d{4,9}/[^\\s\"<>]+")
  sub("[.,;:)\\]]+$", "", doi)
}

# Whether the link of the button appears in the data availability
# statement. A link with a DOI is compared as a DOI, so that
# "https://doi.org/10.5281/zenodo.1" and "doi: 10.5281/zenodo.1" agree. A
# link to an NCBI BioProject is compared by its accession (PRJNA871216),
# because statements name the accession and seldom the link. Any other link
# is compared without its scheme, "www." and a closing slash.
# Missing when the article has no button; FALSE when it has a button and no
# statement.
accessible_data_in_das <- function(accessible_data_url, das) {
  statement <- tolower(dplyr::coalesce(das, ""))
  doi <- doi_in_text(accessible_data_url)
  address <- tolower(accessible_data_url)
  address <- sub("^https?://", "", address)
  address <- sub("^www\\.", "", address)
  address <- sub("/+$", "", address)
  accession <- stringr::str_extract(address, "(?<=/bioproject/)prj[a-z]{2}\\d+$")
  needle <- dplyr::coalesce(doi, accession, address)
  found <- mapply(
    function(n, s) if (is.na(n)) NA else grepl(n, s, fixed = TRUE),
    needle, statement,
    USE.NAMES = FALSE
  )
  as.logical(found)
}

# Add accessible_data_url and accessible_data_in_das after das_repo_name.
add_accessible_data <- function(data, accessible_data_file) {
  snapshot <- read_accessible_data(accessible_data_file, data)
  data |>
    dplyr::left_join(snapshot, by = "doi") |>
    dplyr::mutate(
      accessible_data_in_das = accessible_data_in_das(accessible_data_url, das)
    ) |>
    dplyr::relocate(
      accessible_data_url, accessible_data_in_das, .after = das_repo_name
    )
}

# Shared code: level, link and source (man-owdlandscape#18) ------------------

# The scan written by data-raw/ploswater_fulltext.R: one row per article
# with the level, link and source that the rules propose. As for the
# "Accessible Data" link, the build refuses a scan that lacks an article,
# so that "nothing stated" never means "not scanned".
read_code_scan <- function(path, data) {
  scan <- read_strict_csv(path, readr::cols(
    supp_code_files = readr::col_integer(),
    .default = readr::col_character()
  ))
  repeated <- unique(scan$doi[duplicated(scan$doi)])
  if (length(repeated) > 0) {
    stop(path, " lists an article more than once: ",
         paste(repeated, collapse = ", "), call. = FALSE)
  }
  not_scanned <- setdiff(data$doi, scan$doi)
  if (length(not_scanned) > 0) {
    stop(path, " has no row for ", length(not_scanned), " article(s), first: ",
         not_scanned[[1]], ". Run data-raw/ploswater_fulltext.R.", call. = FALSE)
  }
  outside <- setdiff(scan$code_type, code_type_levels())
  if (length(outside) > 0) {
    stop(path, " has a code_type outside the levels: ",
         paste(outside, collapse = ", "), call. = FALSE)
  }
  scan[c("doi", "code_type", "code_url", "code_source")]
}

# The decision sheet of code_type, keyed on doi: code_type, code_url,
# code_source, reason. A decision replaces all three values of the article.
# code_type and reason are required. code_url and code_source may be empty,
# and are empty for "nothing stated".
read_code_fixes <- function(path, data) {
  sheet <- read_doi_sheet(path, data)
  wanted <- c("doi", "code_type", "code_url", "code_source", "reason")
  if (!identical(names(sheet), wanted)) {
    stop(path, " must have the columns ", paste(wanted, collapse = ", "), call. = FALSE)
  }
  if (anyNA(sheet$code_type) || !all(sheet$code_type %in% code_type_levels())) {
    stop(path, " has a code_type outside the levels: ",
         paste(setdiff(sheet$code_type, code_type_levels()), collapse = ", "),
         call. = FALSE)
  }
  if (anyNA(sheet$reason)) {
    stop(path, " has a decision without a reason.", call. = FALSE)
  }
  if (!all(sheet$code_source %in% c(NA, "statement", "text", "both"))) {
    stop(path, " has a code_source that is not statement, text or both.", call. = FALSE)
  }
  nothing <- sheet$code_type == "nothing stated"
  if (any(nothing & (!is.na(sheet$code_url) | !is.na(sheet$code_source)))) {
    stop(path, ' has a link or a source beside "nothing stated".', call. = FALSE)
  }
  if (any(!nothing & is.na(sheet$code_source))) {
    stop(path, " has a level without a code_source.", call. = FALSE)
  }
  sheet
}

# Add code_type, code_url and code_source after accessible_data_in_das: the
# proposal of the scan, replaced by the decision where the sheet has one.
add_code <- function(data, code_scan_file, code_fixes_file) {
  scan <- read_code_scan(code_scan_file, data)
  fixes <- read_code_fixes(code_fixes_file, data)
  rows <- match(fixes$doi, scan$doi)
  for (column in c("code_type", "code_url", "code_source")) {
    scan[[column]][rows] <- fixes[[column]]
  }
  data |>
    dplyr::left_join(scan, by = "doi") |>
    dplyr::mutate(code_type = factor(code_type, levels = code_type_levels())) |>
    dplyr::relocate(
      code_type, code_url, code_source, .after = accessible_data_in_das
    )
}
