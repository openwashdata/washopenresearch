# The committed dictionary and the help pages list the variables of each
# dataset in the order of the dataset, and the dictionary names the class
# of each variable as R reports it.

root <- file.path("..", "..", "..")
dataset_names <- c("washdev", "ws", "jwh", "aqua", "ploswater")

committed_dataset <- function(name) {
  env <- new.env()
  load(file.path(root, "data", paste0(name, ".rda")), envir = env)
  get(name, envir = env)
}

committed_dictionary <- function(name) {
  dictionary <- utils::read.csv(
    file.path(root, "data-raw", "dictionary.csv"),
    stringsAsFactors = FALSE
  )
  dictionary[dictionary$file_name == paste0(name, ".rda"), ]
}

test_that("the dictionary lists the variables in the order of the dataset", {
  for (name in dataset_names) {
    expect_identical(
      committed_dictionary(name)$variable_name,
      names(committed_dataset(name)),
      info = name
    )
  }
})

test_that("the dictionary names the class of every variable", {
  for (name in dataset_names) {
    classes <- vapply(committed_dataset(name), \(x) class(x)[1], "")
    expect_identical(
      committed_dictionary(name)$variable_type,
      unname(classes),
      info = name
    )
  }
})

test_that("the help page lists the variables in the order of the dataset", {
  for (name in dataset_names) {
    lines <- readLines(file.path(root, "R", paste0(name, ".R")))
    items <- regmatches(lines, regexpr("(?<=item[{])[a-z_0-9]+(?=[}])", lines, perl = TRUE))
    expect_identical(items, names(committed_dataset(name)), info = name)
  }
})
