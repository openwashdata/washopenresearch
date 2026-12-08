# Pieces every dataset build shares: reading and applying sheets keyed on an
# article identifier, and the das_type levels.

# Refuse a sheet unless every row can be applied to exactly one article of
# `data`. A sheet that repeats a key or names a key the dataset does not have
# is a mistake in the sheet; applying the rest of it would hide that.
check_sheet_keys <- function(sheet, data, key, path) {
  duplicated_keys <- unique(sheet[[key]][duplicated(sheet[[key]])])
  if (length(duplicated_keys) > 0) {
    stop(path, " lists a ", key, " more than once: ",
         paste(duplicated_keys, collapse = ", "), call. = FALSE)
  }
  unknown_keys <- setdiff(sheet[[key]], data[[key]])
  if (length(unknown_keys) > 0) {
    stop(path, " lists a ", key, " the dataset does not have: ",
         paste(unknown_keys, collapse = ", "), call. = FALSE)
  }
  invisible(sheet)
}

# Read a sheet keyed on paperid (a decision sheet or a DOI backfill) and
# check its keys against `data`.
read_paperid_sheet <- function(path, data) {
  sheet <- read_strict_csv(path, readr::cols(
    paperid = readr::col_integer(),
    .default = readr::col_character()
  ))
  check_sheet_keys(sheet, data, "paperid", path)
}

# Read a sheet keyed on doi and check its keys against `data`. Every column
# is read as text.
read_doi_sheet <- function(path, data) {
  sheet <- read_strict_csv(path, readr::cols(.default = readr::col_character()))
  check_sheet_keys(sheet, data, "doi", path)
}

# Apply a decision sheet: every non-missing value in the sheet's columns
# replaces the value of the article with that key. An empty cell means "no
# decision for this column", so the built value stays.
apply_decisions <- function(data, sheet, columns, key = "paperid") {
  rows <- match(sheet[[key]], data[[key]])
  for (column in columns) {
    decided <- !is.na(sheet[[column]])
    values <- sheet[[column]][decided]
    # Sheets are read as text; keep the dataset column's own type, and refuse
    # a value that does not convert instead of writing a missing value.
    converted <- suppressWarnings(methods::as(values, class(data[[column]])[[1]]))
    if (anyNA(converted)) {
      stop(
        "Decision sheet value for column '", column, "' is not a valid ",
        class(data[[column]])[[1]], ": ",
        paste(values[is.na(converted)], collapse = ", "),
        call. = FALSE
      )
    }
    data[[column]][rows[decided]] <- converted
  }
  data
}

# Apply a sheet of corrections to the record of an article (the key column,
# the corrected columns, reason). It is for an article whose page was read
# wrongly into the raw snapshot, where the snapshot cannot be fetched again.
# A filled cell replaces the value of the snapshot and an empty cell keeps
# it. `reason` says in a sentence what was wrong and where the corrected
# value comes from; every row needs one.
apply_record_fixes <- function(data, sheet, columns, path, key = "paperid") {
  missing_columns <- setdiff(c(key, columns, "reason"), names(sheet))
  if (length(missing_columns) > 0) {
    stop(path, " lacks the columns: ",
         paste(missing_columns, collapse = ", "), call. = FALSE)
  }
  without_reason <- sheet[[key]][is.na(sheet$reason)]
  if (length(without_reason) > 0) {
    stop(path, " has rows without a reason: ",
         paste(without_reason, collapse = ", "), call. = FALSE)
  }
  apply_decisions(data, sheet, columns, key = key)
}

# Take out the articles that the removed-keys sheet lists for `dataset`
# (dataset, key, reason). The sheet is the one way an article leaves a
# dataset: the build drops the row here, and the validation gate accepts
# the loss against the last release because of the same row. A row without
# a reason, and a key the dataset does not have, stop the build.
drop_removed_keys <- function(data, removed_keys_file, dataset, key = "paperid") {
  removed <- read_strict_csv(
    removed_keys_file, readr::cols(.default = readr::col_character())
  )
  removed <- removed[removed$dataset %in% dataset, ]
  if (nrow(removed) == 0) {
    return(data)
  }
  without_reason <- removed$key[is.na(removed$reason)]
  if (length(without_reason) > 0) {
    stop(removed_keys_file, " has rows without a reason: ",
         paste(without_reason, collapse = ", "), call. = FALSE)
  }
  unknown <- setdiff(removed$key, as.character(data[[key]]))
  if (length(unknown) > 0) {
    stop(removed_keys_file, " lists a ", key, " that ", dataset,
         " does not have: ", paste(unknown, collapse = ", "), call. = FALSE)
  }
  data[!as.character(data[[key]]) %in% removed$key, ]
}

# The six das_type levels and what each one means, in the order of the
# factor. This is the one place that states them. The factor of every
# dataset, the decision sheets, the validation gate and the description in
# the data dictionary all read it.
das_type_meanings <- function() {
  c(
    "in paper" =
      "data in full paper scope like supplementary material or appendix or main content",
    "on request" = "data available on request to the authors",
    "available in online repository" =
      "the authors deposited the data of the study in a data repository",
    "available online outside a repository" =
      "data are online in a place that is no such deposit, which covers the authors' own data outside a data repository, like a code hosting platform or a file sharing link, and public third party sources the authors did not deposit to, like portals of governments, agencies and survey programmes",
    "not shareable" = "data is not shareable",
    "no data generated" = "the study produced no datasets"
  )
}

das_type_levels <- function() {
  names(das_type_meanings())
}

# The description of das_type in the data dictionary. It is the same for
# every dataset, and the validation gate refuses a dictionary that describes
# das_type in other words.
das_type_description <- function() {
  meanings <- das_type_meanings()
  paste0(
    "Type of the data availability statement, one of six levels: ",
    paste0("\"", names(meanings), "\" (", meanings, ")", collapse = ", "),
    ". NA if the paper has no data availability statement, or if its ",
    "statement fits none of the six levels."
  )
}

# das_type as every dataset ships it: a factor that declares the six
# levels in their fixed order, whether or not each one occurs. A value
# outside the levels stops the build; it does not turn into a missing value.
das_type_factor <- function(x) {
  unknown <- setdiff(x[!is.na(x)], das_type_levels())
  if (length(unknown) > 0) {
    stop("das_type values outside the six levels: ",
         paste(unknown, collapse = ", "), call. = FALSE)
  }
  factor(x, levels = das_type_levels())
}

# The list of hosts, DOI prefixes and repository names that decides whether
# a place named in a statement is a data repository
# (data-raw/data-repositories.csv). `pattern` is a regular expression that is
# matched against the statement and its links in lower case. `counts` is
# "yes" for a data repository the authors deposit in and "no" for any other
# place. Only the "yes" rows change what the build does: a link that matches
# no "yes" row is a place outside a repository whether or not a "no" row
# names it. The "no" rows record that a host was read and judged.
read_data_repositories <- function(path) {
  repositories <- read_strict_csv(
    path, readr::cols(.default = readr::col_character())
  )
  columns <- c("pattern", "kind", "repository", "counts", "re3data_id", "evidence")
  missing_columns <- setdiff(columns, names(repositories))
  if (length(missing_columns) > 0) {
    stop(path, " lacks the columns: ",
         paste(missing_columns, collapse = ", "), call. = FALSE)
  }
  if (anyNA(repositories$pattern) || anyDuplicated(repositories$pattern) > 0) {
    stop(path, " has an empty or a repeated pattern.", call. = FALSE)
  }
  if (!all(repositories$counts %in% c("yes", "no"))) {
    stop(path, " has a value of counts that is not yes or no.", call. = FALSE)
  }
  if (!all(repositories$kind %in% c("host", "doi prefix", "name"))) {
    stop(path, " has a kind that is not host, doi prefix or name.", call. = FALSE)
  }
  repositories
}

# What counts as a link in a statement: a web address, a DOI, or a bare
# domain such as "mics.unicef.org".
online_link_pattern <- function() {
  paste0(
    "https?://|http//|\\bwww\\.|\\b10\\.\\d{4,}/|",
    "\\b[a-z0-9-]+(\\.[a-z0-9-]+)*\\.(org|com|gov|edu|net|in|info)\\b"
  )
}

# Code hosting and file sharing platforms that statements name without a
# link ("the data are on GitHub").
online_platform_pattern <- function() {
  paste0(
    "github|gitlab\\.|bitbucket\\.org|drive\\.google\\.com|docs\\.google\\.com|",
    "sites\\.google\\.com|\\bbox\\.com|dropbox\\.com|1drv\\.ms|onedrive|",
    "pan\\.baidu\\.com"
  )
}

# Where a statement that shares data online places them. Returns
# - "available in online repository" when the statement or its links name a
#   host, a DOI prefix or a repository name that counts in `repositories`;
# - "available online outside a repository" when the statement holds any
#   other link, a bare domain, or the name of a code hosting or file sharing
#   platform;
# - NA when the statement names no place at all.
# `ignore` is a sentence to leave out of the search for other links: the
# standard sentence of IWA Publishing holds no place, and nothing in it
# should read as one.
classify_online_location <- function(das, das_repo_url, repositories,
                                     ignore = NULL) {
  text <- tolower(paste(
    dplyr::coalesce(das, ""), dplyr::coalesce(das_repo_url, "")
  ))
  counted <- repositories$pattern[repositories$counts == "yes"]
  in_repository <- stringr::str_detect(
    text, paste0("(", counted, ")", collapse = "|")
  )
  rest <- text
  if (!is.null(ignore)) {
    rest <- stringr::str_replace(rest, stringr::fixed(tolower(ignore)), " ")
  }
  elsewhere <- stringr::str_detect(
    rest, paste0(online_link_pattern(), "|", online_platform_pattern())
  )
  dplyr::case_when(
    is.na(das) ~ NA_character_,
    in_repository ~ "available in online repository",
    elsewhere ~ "available online outside a repository",
    .default = NA_character_
  )
}

# The value a decision sheet uses for "no level": the statement was read and
# fits none of the levels, although a rule gives it one. An empty cell
# cannot say this, because an empty cell keeps the built value.
das_type_none <- function() {
  "none"
}

# Apply a das_type decision sheet (the key column, das_type, reason) and
# return das_type as the shared factor. The das_type of a listed article
# replaces the built one and must be one of the six levels or the reserved
# value "none". A row with "none" sets das_type to missing against a rule
# that gives a level. A row with an empty das_type keeps the built value: it
# records that the statement was read and fits none of the levels, and it
# takes the article off the review sheet (see undecided_statements()).
# `reason` says in a sentence why; every row needs one, and the build does
# not use it otherwise.
apply_das_fixes <- function(data, sheet, key, path) {
  missing_columns <- setdiff(c(key, "das_type", "reason"), names(sheet))
  if (length(missing_columns) > 0) {
    stop(path, " lacks the columns: ",
         paste(missing_columns, collapse = ", "), call. = FALSE)
  }
  unknown <- setdiff(
    sheet$das_type[!is.na(sheet$das_type)],
    c(das_type_levels(), das_type_none())
  )
  if (length(unknown) > 0) {
    stop(path, " has a das_type that is not one of the shared levels: ",
         paste(unknown, collapse = ", "), call. = FALSE)
  }
  without_reason <- sheet[[key]][is.na(sheet$reason)]
  if (length(without_reason) > 0) {
    stop(path, " has rows without a reason: ",
         paste(without_reason, collapse = ", "), call. = FALSE)
  }
  data$das_type <- as.character(data$das_type)
  no_level <- sheet$das_type %in% das_type_none()
  data <- apply_decisions(data, sheet[!no_level, ], "das_type", key = key)
  data$das_type[match(sheet[[key]][no_level], data[[key]])] <- NA_character_
  data$das_type <- das_type_factor(data$das_type)
  data
}

# Sort text with a collation that does not depend on the session locale.
# sort() and as.factor() use the session collation, so the same data gave
# different level orders on macOS and on a Linux runner.
sort_text <- function(x) {
  stringi::stri_sort(x, locale = "en_US")
}

# File types that count as a data file among the supplementary files of an
# article. This is the one place that states them; supp_has_data_file() and
# the description in the data dictionary read it. The list is wide on
# purpose: tables, formats of statistics software, structured text, geodata
# and archives. An archive counts because it can hold any of the others.
# Documents (docx, doc, pdf), images, slides and code files do not count.
supp_data_file_types <- function() {
  c(
    "xlsx", "xls", "ods", "csv", "tsv",
    "dta", "sav", "rds", "rda",
    "json", "xml", "txt", "asc", "dat",
    "kml", "shp", "nc",
    "zip", "gz", "rar", "7z"
  )
}

# The file types named in one value of supp_file_type, in lower case. The
# values separate types with ";" (and "&" or "," in older rows), and some
# name a type by the last part of its media type.
supp_file_type_tokens <- function(supp_file_type) {
  tokens <- trimws(strsplit(tolower(supp_file_type), "[;&,]")[[1]])
  tokens <- sub("^vnd\\.openxmlformats-officedocument\\.", "", tokens)
  tokens[tokens %in% "spreadsheetml.sheet"] <- "xlsx"
  tokens[tokens %in% c("vnd.ms-excel", "ms-excel")] <- "xls"
  tokens[nzchar(tokens)]
}

# Whether the supplementary files of an article include a data file: TRUE
# when at least one file type is in supp_data_file_types(), FALSE when the
# article has supplementary files and none is, and missing when the article
# has no supplementary files or their types were not recorded. The variable
# reads file types only. It does not say what a file holds.
supp_has_data_file <- function(is_supp, supp_file_type) {
  types <- supp_data_file_types()
  has <- vapply(
    supp_file_type,
    function(value) {
      if (is.na(value)) {
        return(NA)
      }
      any(supp_file_type_tokens(value) %in% types)
    },
    logical(1),
    USE.NAMES = FALSE
  )
  has[!(is_supp %in% TRUE)] <- NA
  has
}

# The description of supp_has_data_file in the data dictionary, the same
# for every dataset.
supp_has_data_file_description <- function() {
  paste0(
    "Whether the supplementary materials include a data file, judged by ",
    "file type (", paste(supp_data_file_types(), collapse = ", "), "): ",
    "TRUE when at least one file has such a type, FALSE when the paper has ",
    "supplementary materials and none has, missing when the paper has no ",
    "supplementary materials. The variable does not say what a file holds"
  )
}
