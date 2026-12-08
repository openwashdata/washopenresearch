# Corrections of the record of an article and the removal of an article
# (#100): the record fix sheet replaces what the snapshot holds, and the
# removed-keys sheet takes an article out of its dataset.

record_rows <- function() {
  tibble::tibble(
    paperid = 1:3,
    title = c("First article", "First article", "Third article"),
    doi = c("10.1/a", NA, "10.1/c")
  )
}

write_sheet <- function(header, lines, env = parent.frame()) {
  path <- withr::local_tempfile(fileext = ".csv", .local_envir = env)
  writeLines(c(header, lines), path)
  path
}

test_that("a record fix replaces the filled cells and keeps the others", {
  path <- write_sheet("paperid,title,doi,reason", "2,Second article,,title of article 1")
  fixed <- apply_record_fixes(
    record_rows(), read_paperid_sheet(path, record_rows()), c("title", "doi"), path
  )
  expect_equal(fixed$title, c("First article", "Second article", "Third article"))
  expect_equal(fixed$doi, c("10.1/a", NA, "10.1/c"))
})

test_that("a record fix without a reason stops the build", {
  path <- write_sheet("paperid,title,doi,reason", "2,Second article,10.1/b,")
  expect_error(
    apply_record_fixes(
      record_rows(), read_paperid_sheet(path, record_rows()), c("title", "doi"), path
    ),
    "rows without a reason: 2"
  )
})

test_that("a record fix sheet without one of its columns stops the build", {
  path <- write_sheet("paperid,title,reason", "2,Second article,wrong title")
  expect_error(
    apply_record_fixes(
      record_rows(), read_paperid_sheet(path, record_rows()), c("title", "doi"), path
    ),
    "lacks the columns: doi"
  )
})

test_that("an article listed for the dataset is removed, others stay", {
  path <- write_sheet(
    "dataset,key,reason",
    c("washdev,2,second copy of article 3", "ws,1,belongs to another dataset")
  )
  kept <- drop_removed_keys(record_rows(), path, "washdev")
  expect_equal(kept$paperid, c(1L, 3L))
  expect_equal(drop_removed_keys(record_rows(), path, "jwh"), record_rows())
})

test_that("a removal without a reason stops the build", {
  path <- write_sheet("dataset,key,reason", "washdev,2,")
  expect_error(drop_removed_keys(record_rows(), path, "washdev"), "without a reason: 2")
})

test_that("a removal of an article the dataset does not have stops the build", {
  path <- write_sheet("dataset,key,reason", "washdev,9,gone")
  expect_error(drop_removed_keys(record_rows(), path, "washdev"), "does not have: 9")
})
