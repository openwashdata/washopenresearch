# Shape and content guarantees for the exported datasets.
# The package had no tests before v0.4.0; these cover the two things that
# would be expensive to get wrong: a dataset silently losing rows, and the
# author email columns coming back.
#
# The tests state invariants, not a snapshot of one release: the live
# datasets grow with every monthly update, so their row counts have a floor
# and no fixed value.

test_that("live datasets never fall below their v0.4.0 row counts", {
  expect_gte(nrow(washdev), 1173)
  expect_gte(nrow(ws), 4884)
  expect_gte(nrow(jwh), 2013)
  # 436 rows in v0.4.0, two of them duplicates
  expect_gte(nrow(ploswater), 434)
  # first exported in 0.5.0
  expect_gte(nrow(aqua), 1819)
})

test_that("every article appears once per dataset", {
  expect_false(anyDuplicated(washdev$paperid) > 0)
  expect_false(anyDuplicated(ws$paperid) > 0)
  expect_false(anyDuplicated(jwh$paperid) > 0)
  expect_false(anyDuplicated(aqua$paperid) > 0)
  expect_false(anyDuplicated(ploswater$doi) > 0)
})

test_that("no dataset carries author email addresses", {
  # Removed in 0.4.0 as personal data that earns nothing analytically.
  # See drop_author_emails() in data-raw/helpers.R.
  datasets <- list(
    washdev = washdev, ws = ws, jwh = jwh, aqua = aqua,
    ploswater = ploswater
  )
  for (name in names(datasets)) {
    expect_false(
      any(grepl("email", names(datasets[[name]]), ignore.case = TRUE)),
      label = paste0(name, " has no email column")
    )
  }
})

test_that("no free-text field carries an email address", {
  # Dropping the structured columns is not enough: authors write addresses
  # into the statements themselves. redact_inline_emails() masks the local
  # part and keeps the domain.
  pattern <- "[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}"
  datasets <- list(
    washdev = washdev, ws = ws, jwh = jwh, aqua = aqua,
    ploswater = ploswater
  )
  for (name in names(datasets)) {
    data <- datasets[[name]]
    # Text columns and the levels of factor columns.
    text <- unlist(lapply(data, function(column) {
      if (is.character(column)) column else if (is.factor(column)) levels(column)
    }))
    expect_false(any(grepl(pattern, text)), label = paste0(name, " has no inline address"))
  }
})

test_that("no affiliation or statement carries a phone or fax number", {
  # Older articles print a phone and a fax number after the affiliation,
  # and some statements name one. remove_contact_details() in
  # data-raw/helpers.R cuts or masks them; these are its number patterns.
  number <- paste0(
    "([(]?(\\+|\\b00)[0-9]{1,3}[)]?[ -]?[(]?[0-9][0-9 ()-]{6,}[0-9]",
    "|\\b(0?1-)?[0-9]{3}-[0-9]{3}-[0-9]{4}\\b",
    "|\\([0-9]{3}\\) ?[0-9]{3}-[0-9]{4})"
  )
  datasets <- list(
    washdev = washdev, ws = ws, jwh = jwh, aqua = aqua,
    ploswater = ploswater
  )
  columns <- c(
    "first_author_affiliation", "correspondence_author_affiliation", "das"
  )
  for (name in names(datasets)) {
    text <- unlist(datasets[[name]][columns], use.names = FALSE)
    expect_false(
      any(grepl(number, text, perl = TRUE)),
      label = paste0(name, " has no phone or fax number")
    )
  }
})

test_that("no URL carries an access token", {
  # A pre-signed Zenodo link grants access to a restricted record, so the
  # token is stripped and the bare record URL kept. Same reasoning as the
  # expired Silverchair signatures in #10.
  datasets <- list(
    washdev = washdev, ws = ws, jwh = jwh, aqua = aqua,
    ploswater = ploswater
  )
  # A JWT after "token=", or any access_token parameter. The "=" sits in a
  # character class so that this file holds no literal a secret scanner
  # reads as a credential assignment.
  leaked_token <- "token[=]eyJ|access_token[=]"
  for (name in names(datasets)) {
    data <- datasets[[name]]
    text_columns <- names(data)[vapply(data, is.character, logical(1))]
    found <- vapply(
      text_columns,
      function(column) any(grepl(leaked_token, data[[column]])),
      logical(1)
    )
    expect_false(any(found), label = paste0(name, " has no access token"))
  }
})

test_that("no statement states a password", {
  # Authors sometimes write the login of an FTP site or a share into their
  # statement. The package does not pass credentials on; the build replaces
  # the password and keeps the sentence.
  datasets <- list(
    washdev = washdev, ws = ws, jwh = jwh, aqua = aqua,
    ploswater = ploswater
  )
  stated_password <- "(password|passcode)\\s*[:=]"
  for (name in names(datasets)) {
    data <- datasets[[name]]
    text <- unlist(lapply(data, function(column) {
      if (is.character(column)) column else if (is.factor(column)) levels(column)
    }))
    expect_false(
      any(grepl(stated_password, text, ignore.case = TRUE)),
      label = paste0(name, " states no password")
    )
  }
})

test_that("country columns hold no three letter codes", {
  # The columns are documented as United Nations country names. washdev
  # shipped ISO codes for 33 correspondence authors up to v0.4.0.
  datasets <- list(
    washdev = washdev, ws = ws, jwh = jwh, aqua = aqua,
    ploswater = ploswater
  )
  for (name in names(datasets)) {
    data <- datasets[[name]]
    country_columns <- grep("affiliation_country$", names(data), value = TRUE)
    values <- unlist(data[country_columns], use.names = FALSE)
    expect_false(
      any(grepl("^[A-Z]{3}$", values)),
      label = paste0(name, " has no three letter country code")
    )
  }
})

test_that("the IWA datasets share one schema", {
  # washdev, ws, jwh and aqua come off the same scraper and are cleaned by
  # process_iwa_journal(), so they must stay column-identical.
  expect_setequal(names(ws), names(washdev))
  expect_setequal(names(jwh), names(washdev))
  expect_setequal(names(aqua), names(washdev))
  # The same column has the same type in all four, so the datasets stack.
  types <- function(data) vapply(data[names(washdev)], \(x) class(x)[1], "")
  expect_identical(types(ws), types(washdev))
  expect_identical(types(jwh), types(washdev))
  expect_identical(types(aqua), types(washdev))
})

test_that("issue is an integer in every dataset", {
  # Types are fixed from 1.0.0 on. A combined issue has its first number.
  expect_type(washdev$issue, "integer")
  expect_type(ws$issue, "integer")
  expect_type(jwh$issue, "integer")
  expect_type(aqua$issue, "integer")
  expect_type(ploswater$issue, "integer")
  # Only the supplement issues of jwh (volumes 4 to 7) have no number.
  expect_false(anyNA(washdev$issue))
  expect_false(anyNA(ws$issue))
  expect_false(anyNA(aqua$issue))
  expect_false(anyNA(ploswater$issue))
  expect_true(all(grepl("/S[0-9]+/", jwh$paper_url[is.na(jwh$issue)])))
})

test_that("das_type has the same six levels in every dataset", {
  # A statement that fits none of the levels has a missing das_type; its
  # text is in das.
  six_levels <- c(
    "in paper", "on request", "available in online repository",
    "available online outside a repository", "not shareable",
    "no data generated"
  )
  for (data in list(washdev, ws, jwh, aqua, ploswater)) {
    expect_s3_class(data$das_type, "factor")
    expect_identical(levels(data$das_type), six_levels)
  }
})

test_that("supp_has_data_file is logical and set for articles with supplements", {
  for (data in list(washdev, ws, jwh, aqua, ploswater)) {
    expect_type(data$supp_has_data_file, "logical")
    expect_false(any(is.na(data$supp_has_data_file) & data$is_supp %in% TRUE))
    expect_true(all(is.na(data$supp_has_data_file[!(data$is_supp %in% TRUE)])))
  }
})

test_that("the Accessible Data link of ploswater is consistent", {
  expect_type(ploswater$accessible_data_url, "character")
  expect_type(ploswater$accessible_data_in_das, "logical")
  # The comparison with the statement exists exactly where a link exists.
  expect_identical(
    is.na(ploswater$accessible_data_url),
    is.na(ploswater$accessible_data_in_das)
  )
})

test_that("the code variables of ploswater are consistent", {
  expect_s3_class(ploswater$code_type, "factor")
  expect_false(anyNA(ploswater$code_type))
  nothing <- ploswater$code_type == "nothing stated"
  # A source exactly where a level is; a link only where a level is.
  expect_identical(is.na(ploswater$code_source), nothing)
  expect_true(all(is.na(ploswater$code_url[nothing])))
  expect_true(all(ploswater$code_source %in% c(NA, "statement", "text", "both")))
})

test_that("no dataset holds list columns", {
  # List columns break the flat-file exports (issue #8).
  for (data in list(washdev, ws, jwh, aqua, ploswater)) {
    expect_false(any(vapply(data, is.list, logical(1))))
  }
})

test_that("every flagged data availability statement has its text", {
  # aqua stayed out of v0.4.0 because a guessed column type had dropped all
  # 539 of its statements while the flag still said they existed.
  for (data in list(washdev, ws, jwh, aqua, ploswater)) {
    expect_false(any(data$has_das %in% TRUE & is.na(data$das)))
  }
})
