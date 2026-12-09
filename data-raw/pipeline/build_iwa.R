# Build an IWA journal dataset (washdev, ws, jwh, aqua) from its raw snapshot.
# The journals come off one scraper and share one schema, so one function
# builds all of them. What differs in the processing is listed in
# iwa_config(); which sheets a journal has is wired in _targets.R, because
# every sheet is a tracked input of the pipeline.

# Rules mapping a data availability statement onto the shared das_type
# levels, applied in order. A statement no rule maps gets no das_type and is
# listed in the journal's review sheet, until a row in the journal's
# decision sheet (data-raw/<journal>-das-fixes.csv) settles it.
#
# washdev has its own, older rule set. It is kept as it was when the dataset
# was first published, because changing a rule reclassifies shipped rows.
# One rule was added for version 1.0.0, see iwa_not_shareable_rule().
washdev_das_rules <- function() {
  c(
    iwa_not_shareable_rule(),
    "^All relevant data are available from.*" = "available in online repository",
    "^All relevant data used in this study are available from online repositories.*" = "available in online repository",
    ".*available on Zenodo.*" = "available in online repository",
    "^All relevant data are included in the paper.*" = "in paper",
    ".+readers should contact the corresponding author.*" = "on request"
  )
}

# The standard sentence of IWA Publishing for data that are not public:
# "Data cannot be made publicly available; readers should contact the
# corresponding author for details." It says the data cannot be shared and
# offers no data, so it is "not shareable". The rule matches the sentence
# alone, with or without its semicolon and with stray punctuation at the
# end. A statement that adds anything to the sentence falls through to the
# rules below, which read "readers should contact the corresponding author"
# as "on request"; such statements are few and are settled in the decision
# sheets. The rule stands first in both rule sets.
iwa_not_shareable_rule <- function() {
  c(
    "^Data cannot be made publicly available;? readers should contact the corresponding author for details[.;\\s]*$" = "not shareable"
  )
}

# The standard sentence of IWA Publishing for data in a repository. It names
# no place, so classify_online_location() leaves it out when it looks for a
# link.
iwa_repository_sentence <- function() {
  "All relevant data are available from an online repository or repositories"
}

# The rule set for every IWA journal added after washdev.
iwa_das_rules <- function() {
  c(
    iwa_not_shareable_rule(),
    "^All relevant data are (included in|available)( from)? an? online repositor.*" = "available in online repository",
    "^All relevant data are available from.*" = "available in online repository",
    ".*available on Zenodo.*" = "available in online repository",
    "^All relevant data are available online\\.?$" = "available in online repository",
    "^All relevant data are included in the paper.*" = "in paper",
    ".+readers should contact the corresponding author.*" = "on request",
    ".*available from the corresponding author.*" = "on request"
  )
}

# The issue as an integer, the same type in every dataset. The raw snapshot
# keeps the label of the journal site. A combined issue ("5-6") takes its
# first number. A supplement issue ("S1") has no issue number and is
# missing, because 1 would place it in the regular issue 1 of the volume.
# The label stays in paper_url.
issue_number <- function(issue) {
  as.integer(stringr::str_extract(as.character(issue), "^[0-9]+"))
}

# What differs between the IWA journals.
# - split_supp_file_type: washdev lists one file type per supplement file,
#   "; "-delimited like the other multi-value columns; the other journals
#   keep the scraper's " & " separator.
iwa_config <- function(journal) {
  r_scraper_journal <- list(
    split_supp_file_type = FALSE,
    das_rules = iwa_das_rules()
  )
  configs <- list(
    washdev = list(
      split_supp_file_type = TRUE,
      das_rules = washdev_das_rules()
    ),
    ws = r_scraper_journal,
    jwh = r_scraper_journal,
    aqua = r_scraper_journal
  )
  if (!journal %in% names(configs)) {
    stop("No IWA configuration for journal '", journal, "'.", call. = FALSE)
  }
  configs[[journal]]
}

# Apply the mapping rules in order; each rule replaces a matching statement
# with its das_type level.
map_das_type <- function(x, rules) {
  for (pattern in names(rules)) {
    x <- stringr::str_replace(x, pattern, rules[[pattern]])
  }
  x
}

# The das_type of each article by the journal's rules, as text. The rules
# read the raw das_type column. The scraper fills it with the statement, or
# with the journal's standard sentence on online repositories alone when a
# statement opens with that sentence. Where a row has a statement and an
# empty raw das_type, the statement itself is read: seven washdev rows of
# volume 13 issue 12, written in December 2024 by the scraper of that time,
# are such rows. A statement the rules do not turn into one of the six
# levels gets no das_type.
#
# A statement the rules map to "available in online repository" is then
# split by the place it names (see classify_online_location()): a data
# repository of the host list keeps the level, any other link gives
# "available online outside a repository". A statement that names no place
# at all keeps "available in online repository", because das_type records
# what the statement says.
classify_iwa_das <- function(das, raw_das_type, rules,
                             das_repo_url = NA_character_,
                             repositories = NULL) {
  mapped <- map_das_type(dplyr::coalesce(raw_das_type, das), rules)
  mapped <- dplyr::if_else(mapped %in% das_type_levels(), mapped, NA_character_)
  if (is.null(repositories)) {
    return(mapped)
  }
  location <- classify_online_location(
    das, das_repo_url, repositories, ignore = iwa_repository_sentence()
  )
  dplyr::if_else(
    mapped %in% "available in online repository" & !is.na(location),
    location, mapped
  )
}

# Build one IWA dataset. The sheet arguments are paths, or NULL for a
# journal that has no such sheet. `repositories_file` is the host list
# data-raw/data-repositories.csv. `dataset` is the name of the dataset in
# the removed-keys sheet; the articles listed there leave the dataset at
# the end of the build, so every other sheet can still name them.
build_iwa <- function(raw_file, config, repositories_file,
                      country_fixes_file = NULL,
                      supp_type_fixes_file = NULL,
                      doi_backfill_file = NULL,
                      das_fixes_file = NULL,
                      record_fixes_file = NULL,
                      removed_keys_file = NULL,
                      dataset = NULL) {
  data <- process_iwa_journal(raw_file)

  # Corrections of the record come first, so that everything below reads
  # the corrected values. A corrected DOI also keeps the backfill out.
  if (!is.null(record_fixes_file)) {
    data <- apply_record_fixes(
      data, read_paperid_sheet(record_fixes_file, data),
      c("title", "doi"), record_fixes_file
    )
  }

  if (!is.null(country_fixes_file)) {
    data <- apply_decisions(
      data,
      read_paperid_sheet(country_fixes_file, data),
      c("first_author_affiliation_country",
        "correspondence_author_affiliation_country")
    )
  }

  if (!is.null(supp_type_fixes_file)) {
    data <- apply_decisions(
      data, read_paperid_sheet(supp_type_fixes_file, data), "supp_file_type"
    )
  }
  if (config$split_supp_file_type) {
    data <- dplyr::mutate(data, supp_file_type = strsplit(supp_file_type, " & "))
  }

  repositories <- read_data_repositories(repositories_file)
  data <- data |>
    dplyr::mutate(dplyr::across(
      c(supp_file_type, supp_url, das_repo_url, keywords),
      collapse_list_col
    )) |>
    dplyr::mutate(das_type = classify_iwa_das(
      das, das_type, config$das_rules, das_repo_url, repositories
    )) |>
    dplyr::mutate(
      supp_has_data_file = supp_has_data_file(is_supp, supp_file_type),
      .after = supp_url
    )

  data <- dplyr::mutate(data, issue = issue_number(issue))

  # Backfilled DOIs only fill articles the scraper found no DOI for.
  if (!is.null(doi_backfill_file)) {
    backfill <- read_paperid_sheet(doi_backfill_file, data)
    data <- data |>
      dplyr::left_join(backfill, by = "paperid", suffix = c("", "_backfill")) |>
      dplyr::mutate(doi = dplyr::coalesce(doi, doi_backfill), doi_backfill = NULL)
  }

  data <- drop_author_emails(data)
  data <- remove_contact_details(data)

  # The decisions of the das_type decision sheet come after every other
  # sheet, and das_type leaves the build as the shared factor with or
  # without a sheet.
  if (is.null(das_fixes_file)) {
    data <- dplyr::mutate(data, das_type = das_type_factor(das_type))
  } else {
    data <- apply_das_fixes(
      data, read_paperid_sheet(das_fixes_file, data), "paperid", das_fixes_file
    )
  }

  if (is.null(removed_keys_file)) {
    return(data)
  }
  drop_removed_keys(data, removed_keys_file, dataset)
}
