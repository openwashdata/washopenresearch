# Where a statement places data that are online: in a data repository of the
# host list, or online outside a repository. The host list is
# data-raw/data-repositories.csv.

test_repositories <- function() {
  tibble::tibble(
    pattern = c("10\\.5281/", "zenodo\\.org", "\\bosf\\b", "genbank", "github\\.com"),
    kind = c("doi prefix", "host", "name", "name", "host"),
    repository = c("Zenodo", "Zenodo", "OSF", "GenBank", "GitHub"),
    counts = c("yes", "yes", "yes", "yes", "no"),
    re3data_id = NA_character_,
    evidence = "x"
  )
}

standard <- "All relevant data are available from an online repository or repositories"

test_that("a host, a DOI prefix or a name that counts gives the repository level", {
  das <- c(
    "The data are at https://zenodo.org/records/1.",
    "The data have the DOI 10.5281/zenodo.1.",
    "The data are on OSF.",
    "Sequences were submitted to GenBank."
  )
  expect_equal(
    classify_online_location(das, NA_character_, test_repositories()),
    rep("available in online repository", 4)
  )
})

test_that("the link column is read as well as the statement", {
  expect_equal(
    classify_online_location(
      "The data are public.", "https://doi.org/10.5281/zenodo.1", test_repositories()
    ),
    "available in online repository"
  )
})

test_that("any other link, a bare domain or GitHub gives the level outside a repository", {
  das <- c(
    "The data are at https://dhsprogram.com/data/.",
    "The data are on the MICS website (mics.unicef.org).",
    "The data are uploaded on GitHub.",
    "The files are at https://drive.google.com/file/1."
  )
  expect_equal(
    classify_online_location(das, NA_character_, test_repositories()),
    rep("available online outside a repository", 4)
  )
})

test_that("a repository that counts wins over another link in the same statement", {
  das <- "Code is at https://github.com/a/b and data at https://zenodo.org/records/1."
  expect_equal(
    classify_online_location(das, NA_character_, test_repositories()),
    "available in online repository"
  )
})

test_that("a row with counts no changes nothing", {
  without <- test_repositories()[1:4, ]
  das <- "The data are at https://github.com/a/b."
  expect_equal(
    classify_online_location(das, NA_character_, test_repositories()),
    classify_online_location(das, NA_character_, without)
  )
})

test_that("a statement that names no place, and no statement, give no value", {
  expect_equal(
    classify_online_location(
      c(paste0(standard, "."), "Data are available.", NA),
      NA_character_, test_repositories(), ignore = standard
    ),
    rep(NA_character_, 3)
  )
})

test_that("an IWA statement mapped to the repository level is split by its place", {
  raw <- rep(standard, 4)
  das <- c(
    paste0(standard, " (https://zenodo.org/records/1)."),
    paste0(standard, " (https://dhsprogram.com/)."),
    paste0(standard, "."),
    paste0(standard, " (see section 2.2).")
  )
  for (rules in list(washdev_das_rules(), iwa_das_rules())) {
    expect_equal(
      classify_iwa_das(das, raw, rules, NA_character_, test_repositories()),
      c(
        "available in online repository",
        "available online outside a repository",
        # The bare standard sentence keeps the level: das_type records what
        # the statement says.
        "available in online repository",
        "available in online repository"
      )
    )
  }
})

test_that("an IWA statement of another level is not touched by a link", {
  das <- paste(
    "All relevant data are included in the paper or its Supplementary",
    "Information (https://zenodo.org/records/1)."
  )
  expect_equal(
    classify_iwa_das(das, das, iwa_das_rules(), NA_character_, test_repositories()),
    "in paper"
  )
})

test_that("PLOS Water statements follow the precedence of the rules", {
  das <- c(
    "No new data were generated. Code is at https://zenodo.org/records/1.",
    "All data are at https://zenodo.org/records/1 and in the Supporting Information.",
    "Data are in the Supporting Information. Code is at https://github.com/a/b.",
    "Data are available on request. See https://example.org/access.",
    "The data cannot be shared. See https://example.org/board.",
    "All data are at https://example.org/portal.",
    "The data are available on GitHub.",
    "The data are stored safely."
  )
  url <- c(
    "https://zenodo.org/records/1", "https://zenodo.org/records/1",
    "https://github.com/a/b", "https://example.org/access",
    "https://example.org/board", "https://example.org/portal", NA, NA
  )
  expect_equal(
    as.character(classify_ploswater_das(rep(TRUE, 8), das, url, test_repositories())),
    c(
      "no data generated", "available in online repository", "in paper",
      "on request", "not shareable", "available online outside a repository",
      "available online outside a repository", NA
    )
  )
})

test_that("an article without a statement has no das_type", {
  expect_true(is.na(
    classify_ploswater_das(FALSE, NA_character_, NA_character_, test_repositories())
  ))
})

test_that("the committed host list reads cleanly", {
  withr::local_dir("../../..")
  repositories <- read_data_repositories("data-raw/data-repositories.csv")
  expect_true(all(repositories$counts %in% c("yes", "no")))
  expect_false(anyNA(repositories$evidence))
  # Every pattern is a valid regular expression.
  for (pattern in repositories$pattern) {
    expect_no_error(stringr::str_detect("x", pattern))
  }
  # GitHub and the survey programmes are listed and do not count.
  not_counted <- repositories$pattern[repositories$counts == "no"]
  expect_true(all(c("github\\.com", "dhsprogram\\.com") %in% not_counted))
})

test_that("a host list with a wrong value of counts stops the build", {
  path <- withr::local_tempfile(fileext = ".csv")
  readr::write_csv(
    dplyr::mutate(test_repositories(), counts = "maybe", re3data_id = "x"), path
  )
  expect_error(read_data_repositories(path), "not yes or no")
})
