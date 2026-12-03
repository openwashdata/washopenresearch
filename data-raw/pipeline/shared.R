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

# The five das_type levels and what each one means, in the order of the
# factor. This is the one place that states them. The factor of every
# dataset, the decision sheets, the validation gate and the description in
# the data dictionary all read it.
das_type_meanings <- function() {
  c(
    "available in online repository" =
      "data is shared in a public online repository",
    "in paper" =
      "data in full paper scope like supplementary material or appendix or main content",
    "on request" = "data available on request to the authors",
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
    "Type of the data availability statement, one of five levels: ",
    paste0("\"", names(meanings), "\" (", meanings, ")", collapse = ", "),
    ". NA if the paper has no data availability statement, or if its ",
    "statement fits none of the five levels."
  )
}

# das_type as every dataset ships it: a factor that declares the five
# levels in their fixed order, whether or not each one occurs. A value
# outside the levels stops the build; it does not turn into a missing value.
das_type_factor <- function(x) {
  unknown <- setdiff(x[!is.na(x)], das_type_levels())
  if (length(unknown) > 0) {
    stop("das_type values outside the five levels: ",
         paste(unknown, collapse = ", "), call. = FALSE)
  }
  factor(x, levels = das_type_levels())
}

# Apply a das_type decision sheet (the key column, das_type, reason) and
# return das_type as the shared factor. The das_type of a listed article
# replaces the built one and must be one of the five levels. A row with an
# empty das_type keeps the built value: it records that the statement was
# read and fits none of the levels, and it takes the article off the review
# sheet (see undecided_statements()). `reason` says in a sentence why; every
# row needs one, and the build does not use it otherwise.
apply_das_fixes <- function(data, sheet, key, path) {
  missing_columns <- setdiff(c(key, "das_type", "reason"), names(sheet))
  if (length(missing_columns) > 0) {
    stop(path, " lacks the columns: ",
         paste(missing_columns, collapse = ", "), call. = FALSE)
  }
  unknown <- setdiff(sheet$das_type[!is.na(sheet$das_type)], das_type_levels())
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
  data <- apply_decisions(data, sheet, "das_type", key = key)
  data$das_type <- das_type_factor(data$das_type)
  data
}

# Sort text with a collation that does not depend on the session locale.
# sort() and as.factor() use the session collation, so the same data gave
# different level orders on macOS and on a Linux runner.
sort_text <- function(x) {
  stringi::stri_sort(x, locale = "en_US")
}
