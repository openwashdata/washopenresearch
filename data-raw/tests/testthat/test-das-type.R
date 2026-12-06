# das_type: one set of six levels for every dataset, stated once in
# das_type_meanings(). The level order is fixed by the build, not by the
# locale.

six_levels <- c(
  "in paper", "on request", "available in online repository",
  "available online outside a repository", "not shareable",
  "no data generated"
)

test_that("the six levels have these names and this order", {
  expect_equal(das_type_levels(), six_levels)
})

test_that("all six levels are declared, whether or not each one occurs", {
  x <- c("on request", NA, "in paper", "in paper")
  expect_equal(levels(das_type_factor(x)), six_levels)
  expect_equal(levels(das_type_factor(NA_character_)), six_levels)
})

test_that("values are kept, missing values included", {
  x <- c("on request", NA, "no data generated")
  expect_equal(as.character(das_type_factor(x)), x)
})

test_that("a value outside the six levels stops the build", {
  x <- c("on request", "All relevant data are on a shelf.")
  expect_error(das_type_factor(x), "outside the six levels: All relevant data are on a shelf.")
})

test_that("the dictionary description names every level with its meaning", {
  description <- das_type_description()
  for (level in six_levels) {
    expect_match(description, paste0('"', level, '" ('), fixed = TRUE)
  }
  expect_match(description, "fits none of the six levels", fixed = TRUE)
})

test_that("the description says what a repository is and names both kinds of the sixth level", {
  description <- das_type_description()
  expect_match(
    description,
    "the authors deposited the data of the study in a data repository",
    fixed = TRUE
  )
  expect_match(description, "the authors' own data outside a data repository", fixed = TRUE)
  expect_match(description, "public third party sources", fixed = TRUE)
})

test_that("statements sort the same whatever the session collation", {
  x <- c("b statement", "All data", "a statement", "Zenodo", "all data")
  sorted <- withr::with_collate("C", sort_text(x))
  expect_equal(sorted, withr::with_collate("en_US.UTF-8", sort_text(x)))
  expect_equal(sorted, c("a statement", "all data", "All data", "b statement", "Zenodo"))
})
