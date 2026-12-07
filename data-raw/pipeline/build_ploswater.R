# Build the ploswater dataset from the raw snapshot written by
# data-raw/ploswater.R. Multi-value columns arrive "; "-delimited already,
# so there is no list-column handling here.

# Column types of the raw snapshot.
ploswater_raw_col_types <- function() {
  readr::cols(
    volume = readr::col_integer(),
    issue = readr::col_integer(),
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
build_ploswater <- function(raw_file, das_fixes_file, repositories_file) {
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
    drop_author_emails()
  apply_ploswater_das_fixes(data, das_fixes_file)
}
