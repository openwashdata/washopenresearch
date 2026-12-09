# das_type of the IWA journals: an empty raw das_type is read from the
# statement, a statement no rule maps gets no das_type, and the decision
# sheet of a journal settles what the rules cannot.

iwa_rows <- function() {
  tibble::tibble(
    paperid = 1:4,
    has_das = c(TRUE, TRUE, TRUE, FALSE),
    das = c(
      "All relevant data are included in the paper or its Supplementary Information.",
      "Data may be shared upon request.",
      "A template text that says nothing about the data.",
      NA
    ),
    das_type = c("in paper", NA, NA, NA)
  )
}

write_iwa_fixes <- function(lines, env = parent.frame()) {
  path <- withr::local_tempfile(fileext = ".csv", .local_envir = env)
  writeLines(c("paperid,das_type,reason", lines), path)
  path
}

test_that("a statement with an empty raw das_type is read from the statement", {
  # The seven washdev rows of volume 13 issue 12.
  das <- "All relevant data are included in the paper or its Supplementary Information."
  expect_equal(classify_iwa_das(das, NA_character_, washdev_das_rules()), "in paper")
  expect_equal(
    classify_iwa_das(paste(das, "The following materials are available."),
                     NA_character_, washdev_das_rules()),
    "in paper"
  )
})

test_that("a filled raw das_type is what the rules read", {
  # The scraper shortens a statement that opens with the standard sentence
  # on online repositories, so the raw das_type differs from the statement.
  raw <- "All relevant data are available from an online repository or repositories"
  das <- paste0(raw, " (https://example.org/data).")
  expect_equal(
    classify_iwa_das(das, raw, washdev_das_rules()),
    "available in online repository"
  )
  expect_equal(
    classify_iwa_das(das, raw, iwa_das_rules()),
    "available in online repository"
  )
})

test_that("the standard sentence on data that cannot be made public is not shareable", {
  sentence <- paste(
    "Data cannot be made publicly available; readers should contact the",
    "corresponding author for details."
  )
  variants <- c(
    sentence,
    paste0(sentence, ";."),
    sub(";", "", sentence, fixed = TRUE)
  )
  for (rules in list(washdev_das_rules(), iwa_das_rules())) {
    expect_equal(
      classify_iwa_das(variants, variants, rules),
      rep("not shareable", 3)
    )
  }
})

test_that("a statement that adds to that sentence stays on request", {
  das <- c(
    paste(
      "Data cannot be made publicly available; readers should contact the",
      "corresponding author for details. Data will be made available on request."
    ),
    paste(
      "Data can be made publicly available upon reasonable request; readers",
      "should contact the corresponding author for details."
    )
  )
  for (rules in list(washdev_das_rules(), iwa_das_rules())) {
    expect_equal(classify_iwa_das(das, das, rules), rep("on request", 2))
  }
})

test_that("a statement no rule maps gets no das_type, and so does no statement", {
  expect_equal(
    classify_iwa_das(
      c("Data may be shared upon request.", NA),
      c("Data may be shared upon request.", NA),
      iwa_das_rules()
    ),
    c(NA_character_, NA_character_)
  )
})

test_that("the washdev rows of volume 13 issue 12 with an empty raw das_type are in paper", {
  # Seven rows of the raw snapshot. One of them, 99226, was a second copy
  # of article 99266 and left the dataset through the removed-keys sheet.
  withr::local_dir("../../..")
  load("data/washdev.rda")
  rows <- washdev[washdev$paperid %in%
                    c(98803, 98841, 99077, 99074, 98932, 99204), ]
  expect_equal(nrow(rows), 6)
  expect_false(99226 %in% washdev$paperid)
  expect_true(all(rows$das_type == "in paper"))
})

test_that("a decision sets the das_type of an IWA article", {
  path <- write_iwa_fixes("2,on request,the data may be shared upon request")
  fixed <- apply_das_fixes(iwa_rows(), read_paperid_sheet(path, iwa_rows()), "paperid", path)
  expect_equal(as.character(fixed$das_type), c("in paper", "on request", NA, NA))
  expect_equal(levels(fixed$das_type), das_type_levels())
})

test_that("a row with an empty das_type keeps the built value", {
  path <- write_iwa_fixes(c("1,,read and left as built", "3,,fits none of the levels"))
  fixed <- apply_das_fixes(iwa_rows(), read_paperid_sheet(path, iwa_rows()), "paperid", path)
  expect_equal(as.character(fixed$das_type), c("in paper", NA, NA, NA))
})

test_that("a row with the value none takes away the built level", {
  path <- write_iwa_fixes(c("1,none,an earlier publication is no place for data"))
  fixed <- apply_das_fixes(iwa_rows(), read_paperid_sheet(path, iwa_rows()), "paperid", path)
  expect_equal(as.character(fixed$das_type), c(NA_character_, NA, NA, NA))
  expect_equal(levels(fixed$das_type), das_type_levels())
  # The article is decided, so it does not come back on the review sheet.
  fixed$has_das <- iwa_rows()$has_das
  expect_equal(undecided_statements(fixed, 1L)$paperid, 2:3)
})

test_that("none and a level in one sheet both apply", {
  path <- write_iwa_fixes(c("1,none,x", "2,on request,y"))
  fixed <- apply_das_fixes(iwa_rows(), read_paperid_sheet(path, iwa_rows()), "paperid", path)
  expect_equal(as.character(fixed$das_type), c(NA, "on request", NA, NA))
})

test_that("a row without a reason stops the build", {
  path <- write_iwa_fixes("2,on request,")
  expect_error(
    apply_das_fixes(iwa_rows(), read_paperid_sheet(path, iwa_rows()), "paperid", path),
    "rows without a reason: 2"
  )
})

test_that("a sheet without the reason column stops the build", {
  path <- withr::local_tempfile(fileext = ".csv")
  writeLines(c("paperid,das_type", "2,on request"), path)
  expect_error(
    apply_das_fixes(iwa_rows(), read_paperid_sheet(path, iwa_rows()), "paperid", path),
    "lacks the columns: reason"
  )
})

test_that("a das_type outside the six levels stops the build", {
  path <- write_iwa_fixes("2,upon request,x")
  expect_error(
    apply_das_fixes(iwa_rows(), read_paperid_sheet(path, iwa_rows()), "paperid", path),
    "not one of the shared levels: upon request"
  )
})

test_that("the review sheet lists statements without das_type that no row decides", {
  data <- iwa_rows()
  data$das_type <- das_type_factor(data$das_type)
  expect_equal(undecided_statements(data, integer())$paperid, 2:3)
  # Article 3 is decided to stay without a das_type; article 4 has no statement.
  expect_equal(undecided_statements(data, 3L)$paperid, 2L)
})

test_that("every committed das_type sheet names the six levels or none, with a reason", {
  withr::local_dir("../../..")
  keys <- c(washdev = "paperid", ws = "paperid", jwh = "paperid", aqua = "paperid",
            ploswater = "doi")
  for (name in names(keys)) {
    sheet <- readr::read_csv(
      file.path("data-raw", paste0(name, "-das-fixes.csv")),
      col_types = readr::cols(.default = readr::col_character())
    )
    expect_equal(names(sheet), c(keys[[name]], "das_type", "reason"), info = name)
    expect_true(
      all(is.na(sheet$das_type) |
            sheet$das_type %in% c(das_type_levels(), das_type_none())),
      info = name
    )
    expect_false(anyNA(sheet$reason), info = name)
    expect_false(anyDuplicated(sheet[[keys[[name]]]]) > 0, info = name)
  }
})
