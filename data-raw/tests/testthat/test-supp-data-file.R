# supp_has_data_file: whether the supplementary files of an article include
# a data file, judged by file type alone.

test_that("a data file type among the supplementary files gives TRUE", {
  expect_equal(
    supp_has_data_file(
      c(TRUE, TRUE, TRUE, TRUE),
      c("xlsx", "docx; csv", "pdf & zip", "docx, xlsx")
    ),
    c(TRUE, TRUE, TRUE, TRUE)
  )
})

test_that("documents, images and code files alone give FALSE", {
  expect_equal(
    supp_has_data_file(
      c(TRUE, TRUE, TRUE),
      c("docx", "pdf; tif; png", "r; py; do")
    ),
    c(FALSE, FALSE, FALSE)
  )
})

test_that("an article without supplementary files has no value", {
  expect_equal(
    supp_has_data_file(c(FALSE, NA, TRUE), c(NA, NA, NA)),
    c(NA, NA, NA)
  )
  # A file type on a row that says it has no supplement does not count.
  expect_equal(supp_has_data_file(FALSE, "xlsx"), NA)
})

test_that("media type names and upper case are read as file types", {
  expect_equal(
    supp_has_data_file(
      c(TRUE, TRUE, TRUE),
      c(
        "vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        "vnd.openxmlformats-officedocument.wordprocessingml.document",
        "XLSX"
      )
    ),
    c(TRUE, FALSE, TRUE)
  )
})

test_that("a word that only contains a file type does not count", {
  expect_equal(supp_has_data_file(TRUE, "ascii; dataset; unzip"), FALSE)
})

test_that("the dictionary description names every file type", {
  description <- supp_has_data_file_description()
  for (type in supp_data_file_types()) {
    expect_true(grepl(paste0("\\b", type, "\\b"), description), label = type)
  }
})
