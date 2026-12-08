# The "Accessible Data" link of PLOS Water article pages (#99): the snapshot
# of the pages and the comparison of the link with the statement.

write_snapshot <- function(lines, env = parent.frame()) {
  path <- withr::local_tempfile(fileext = ".csv", .local_envir = env)
  writeLines(
    c("doi,fetched_at,http_status,has_element,accessible_data_url", lines),
    path
  )
  path
}

articles <- function() {
  tibble::tibble(
    doi = c("10.1371/journal.pwat.0000001", "10.1371/journal.pwat.0000002"),
    das = c("The code is at DOI: 10.5281/zenodo.1.", "All data are in the paper."),
    das_repo_name = c("zenodo", NA)
  )
}

test_that("the link is compared with the statement as a DOI", {
  expect_equal(
    accessible_data_in_das(
      c("https://doi.org/10.5281/zenodo.1", "https://doi.org/10.5281/ZENODO.1",
        "https://doi.org/10.5281/zenodo.2"),
      c("Data: doi: 10.5281/zenodo.1.", "See https://doi.org/10.5281/zenodo.1",
        "Data: doi: 10.5281/zenodo.1.")
    ),
    c(TRUE, TRUE, FALSE)
  )
})

test_that("a link without a DOI is compared without scheme and closing slash", {
  expect_equal(
    accessible_data_in_das(
      c("https://github.com/a/b/", "http://www.osf.io/abc12", "https://github.com/a/b"),
      c("Code at github.com/a/b.", "Data at https://osf.io/abc12/", "Data at https://osf.io/abc12/")
    ),
    c(TRUE, TRUE, FALSE)
  )
})

test_that("a BioProject link is compared by its accession", {
  expect_equal(
    accessible_data_in_das(
      rep("https://www.ncbi.nlm.nih.gov/bioproject/PRJNA871216", 2),
      c("Reads are in the Sequence Read Archive under PRJNA871216.", "Reads are in the Sequence Read Archive.")
    ),
    c(TRUE, FALSE)
  )
})

test_that("no button gives a missing value, and no statement gives FALSE", {
  expect_equal(accessible_data_in_das(NA_character_, "Data at x."), NA)
  expect_equal(accessible_data_in_das("https://doi.org/10.5281/zenodo.1", NA_character_), FALSE)
})

test_that("the two variables are added after das_repo_name", {
  path <- write_snapshot(c(
    "10.1371/journal.pwat.0000001,2026-12-07T13:00:00Z,200,TRUE,https://doi.org/10.5281/zenodo.1",
    "10.1371/journal.pwat.0000002,2026-12-07T13:00:30Z,200,TRUE,"
  ))
  built <- add_accessible_data(articles(), path)
  expect_equal(
    names(built),
    c("doi", "das", "das_repo_name", "accessible_data_url", "accessible_data_in_das")
  )
  expect_equal(built$accessible_data_url, c("https://doi.org/10.5281/zenodo.1", NA))
  expect_equal(built$accessible_data_in_das, c(TRUE, NA))
})

test_that("an article whose page was not read stops the build", {
  path <- write_snapshot(
    "10.1371/journal.pwat.0000001,2026-12-07T13:00:00Z,200,TRUE,"
  )
  expect_error(add_accessible_data(articles(), path), "no row for 1 article")
})

test_that("a page that did not answer as expected stops the build", {
  path <- write_snapshot(c(
    "10.1371/journal.pwat.0000001,2026-12-07T13:00:00Z,200,TRUE,",
    "10.1371/journal.pwat.0000002,2026-12-07T13:00:30Z,403,FALSE,"
  ))
  expect_error(add_accessible_data(articles(), path), "did not answer as expected")
  repeated <- write_snapshot(c(
    "10.1371/journal.pwat.0000001,2026-12-07T13:00:00Z,200,TRUE,",
    "10.1371/journal.pwat.0000001,2026-12-07T13:00:30Z,200,TRUE,",
    "10.1371/journal.pwat.0000002,2026-12-07T13:01:00Z,200,TRUE,"
  ))
  expect_error(add_accessible_data(articles(), repeated), "more than once")
})
