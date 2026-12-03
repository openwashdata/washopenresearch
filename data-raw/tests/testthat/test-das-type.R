# das_type: one set of five levels for every dataset, stated once in
# das_type_meanings(). The level order is fixed by the build, not by the
# locale.

five_levels <- c(
  "available in online repository", "in paper", "on request",
  "not shareable", "no data generated"
)

test_that("the five levels have these names and this order", {
  expect_equal(das_type_levels(), five_levels)
})

test_that("all five levels are declared, whether or not each one occurs", {
  x <- c("on request", NA, "in paper", "in paper")
  expect_equal(levels(das_type_factor(x)), five_levels)
  expect_equal(levels(das_type_factor(NA_character_)), five_levels)
})

test_that("values are kept, missing values included", {
  x <- c("on request", NA, "no data generated")
  expect_equal(as.character(das_type_factor(x)), x)
})

test_that("a value outside the five levels stops the build", {
  x <- c("on request", "All relevant data are on a shelf.")
  expect_error(das_type_factor(x), "outside the five levels: All relevant data are on a shelf.")
})

test_that("the dictionary description names every level with its meaning", {
  description <- das_type_description()
  for (level in five_levels) {
    expect_match(description, paste0('"', level, '" ('), fixed = TRUE)
  }
  expect_match(description, "fits none of the five levels", fixed = TRUE)
})

test_that("statements sort the same whatever the session collation", {
  x <- c("b statement", "All data", "a statement", "Zenodo", "all data")
  sorted <- withr::with_collate("C", sort_text(x))
  expect_equal(sorted, withr::with_collate("en_US.UTF-8", sort_text(x)))
  expect_equal(sorted, c("a statement", "all data", "All data", "b statement", "Zenodo"))
})
