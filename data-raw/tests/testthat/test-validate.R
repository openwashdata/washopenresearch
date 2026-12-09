# The validation gate rejects a dataset with a defect and passes a clean one.
# Each case starts from one small clean dataset and introduces exactly one
# defect, so a rejection can only come from the rule under test.

clean_dataset <- function() {
  tibble::tibble(
    paperid = 1:3,
    title = c("Handpump functionality", "Chlorine decay", "Latrine use"),
    first_author_affiliation = c("Makerere University, Uganda", "Eawag, Switzerland", NA),
    first_author_affiliation_country = c("Uganda", "Switzerland", NA),
    has_das = c(TRUE, TRUE, FALSE),
    das = c(
      "All relevant data are included in the paper.",
      "Data are available at https://zenodo.org/records/1 (password [removed]).",
      NA
    ),
    das_type = factor(
      c("in paper", "available in online repository", NA),
      levels = das_type_levels()
    )
  )
}

# The dictionary and the removed-keys sheet the gate reads, as temporary
# files matching the clean dataset.
gate_files <- function(data = clean_dataset(), name = "ws", removed = NULL) {
  dictionary <- tempfile(fileext = ".csv")
  readr::write_csv(
    tibble::tibble(
      directory = "data",
      file_name = paste0(name, ".rda"),
      variable_name = names(data),
      variable_type = "x",
      description = ifelse(names(data) == "das_type", das_type_description(), "x")
    ),
    dictionary
  )
  removed_keys <- tempfile(fileext = ".csv")
  if (is.null(removed)) {
    removed <- tibble::tibble(dataset = character(), key = character(), reason = character())
  }
  readr::write_csv(removed, removed_keys)
  list(dictionary = dictionary, removed_keys = removed_keys)
}

validate <- function(data, name = "ws", files = gate_files(name = name), released = NULL) {
  validate_dataset(
    data, name, files$dictionary, files$removed_keys,
    released = released
  )
}

test_that("a clean dataset passes and is returned unchanged", {
  data <- clean_dataset()
  expect_identical(validate(data), data)
})

test_that("a column missing from the data dictionary is rejected", {
  data <- clean_dataset()
  files <- gate_files()
  data$citations <- c(4, 0, 2)
  expect_error(validate(data, files = files), "dictionary_columns.*citations")
})

test_that("a dictionary column missing from the dataset is rejected", {
  files <- gate_files()
  data <- dplyr::select(clean_dataset(), -title)
  expect_error(validate(data, files = files), "dictionary_columns.*title")
})

test_that("a repeated key is rejected", {
  data <- clean_dataset()
  data$paperid[3] <- data$paperid[1]
  expect_error(validate(data), "unique_key")
})

test_that("the key is the DOI for ploswater", {
  data <- dplyr::mutate(clean_dataset(), doi = c("10.1/a", "10.1/b", "10.1/b"))
  files <- gate_files(data, name = "ploswater")
  expect_error(validate(data, name = "ploswater", files = files), "unique_key.*doi")
})

test_that("a list column is rejected", {
  data <- clean_dataset()
  files <- gate_files()
  data$title <- as.list(data$title)
  expect_error(validate(data, files = files), "no_list_columns.*title")
})

test_that("an email column is rejected", {
  data <- dplyr::mutate(clean_dataset(), first_author_email = NA_character_)
  expect_error(validate(data, files = gate_files(data)), "no_email_columns")
})

test_that("an address inside a text column is rejected", {
  data <- clean_dataset()
  data$das[1] <- paste0("Data on request from someone", "@", "example.org")
  expect_error(validate(data), "no_inline_addresses.*das")
})

test_that("an address inside a factor level is rejected", {
  data <- clean_dataset()
  levels(data$das_type)[1] <- paste0("Contact someone", "@", "example.org")
  expect_error(validate(data), "no_inline_addresses.*das_type")
})

test_that("a phone number after an affiliation is rejected", {
  data <- clean_dataset()
  data$first_author_affiliation[1] <- "Makerere University, Uganda Tel: +99 12 345 6789"
  expect_error(validate(data), "no_contact_numbers.*first_author_affiliation")
})

test_that("a phone number inside a statement is rejected", {
  data <- clean_dataset()
  data$das[1] <- "Data on request from the ministry, Tel: +99 417 889 000."
  expect_error(validate(data), "no_contact_numbers.*das")
})

test_that("an access token in a URL is rejected", {
  data <- clean_dataset()
  data$das[2] <- paste0("https://zenodo.org/records/1?tok", "en=", "abc.def.ghi")
  expect_error(validate(data), "no_access_tokens.*das")
})

test_that("a password stated in the text is rejected, a removed one is not", {
  data <- clean_dataset()
  expect_no_error(validate(data))
  data$das[2] <- paste0("Data are on the FTP site (username: reader, pass", "word: ", "letmein).")
  expect_error(validate(data), "no_stated_passwords.*das")
})

test_that("a statement flag without statement text is rejected", {
  data <- clean_dataset()
  data$das[1] <- NA
  expect_error(validate(data), "statement_text")
})

test_that("a das_type with a statement as a level is rejected", {
  data <- clean_dataset()
  levels(data$das_type) <- c(levels(data$das_type), "All relevant data are on a shelf.")
  expect_error(validate(data), "statement_type_levels")
})

test_that("a das_type that does not declare all six levels is rejected", {
  data <- clean_dataset()
  data$das_type <- droplevels(data$das_type)
  expect_error(validate(data), "statement_type_levels")
})

test_that("a das_type with the levels in another order is rejected", {
  data <- clean_dataset()
  data$das_type <- factor(data$das_type, levels = rev(das_type_levels()))
  expect_error(validate(data), "statement_type_levels")
})

test_that("a das_type that is text is rejected", {
  data <- clean_dataset()
  data$das_type <- as.character(data$das_type)
  expect_error(validate(data), "statement_type_levels")
})

test_that("a dictionary that describes das_type in other words is rejected", {
  files <- gate_files()
  dictionary <- readr::read_csv(files$dictionary, col_types = readr::cols(.default = "c"))
  dictionary$description[dictionary$variable_name == "das_type"] <-
    "Type of the data availability statement"
  readr::write_csv(dictionary, files$dictionary)
  expect_error(validate(clean_dataset(), files = files), "statement_type_description")
})

test_that("a country value that is not a UN name is rejected", {
  data <- clean_dataset()
  data$first_author_affiliation_country[1] <- "UGA"
  expect_error(validate(data), "un_country_names.*UGA")
})

test_that("an article lost since the last release is rejected", {
  released <- clean_dataset()
  data <- released[-2, ]
  expect_error(validate(data, released = released), "no_lost_keys.*2")
})

test_that("a lost article listed in the removed-keys sheet is accepted", {
  released <- clean_dataset()
  data <- released[-2, ]
  removed <- tibble::tibble(dataset = "ws", key = "2", reason = "retracted")
  files <- gate_files(removed = removed)
  expect_identical(validate(data, files = files, released = released), data)
})

test_that("a dataset the last release did not have is not checked for lost keys", {
  expect_no_error(validate(clean_dataset(), released = NULL))
})

test_that("every broken rule is named in one message", {
  data <- clean_dataset()
  data$paperid[3] <- data$paperid[1]
  data$das[1] <- NA
  error <- tryCatch(validate(data), error = function(e) conditionMessage(e))
  expect_match(error, "unique_key")
  expect_match(error, "statement_text")
})

# One article, one row (#100) ---------------------------------------------

iwa_keyed_dataset <- function() {
  data <- clean_dataset()
  data$paper_url <- sprintf(
    "https://iwaponline.com/ws/article/1/1/%d/%d/A-title", c(1L, 9L, 17L), data$paperid
  )
  data$doi <- c("10.2166/ws.2001.0001", "10.2166/ws.2001.0002", NA)
  data
}

validate_keyed <- function(data) {
  validate(data, files = gate_files(data = data))
}

test_that("a dataset with one row per DOI and article address passes", {
  data <- iwa_keyed_dataset()
  expect_identical(validate_keyed(data), data)
})

test_that("a DOI on two rows is rejected, and missing DOIs are not counted", {
  data <- iwa_keyed_dataset()
  data$doi[3] <- NA
  data$doi[2] <- toupper(data$doi[1])
  expect_error(validate_keyed(data), "unique_doi.*10\\.2166/ws\\.2001\\.0001")
  data$doi[1:2] <- NA
  expect_no_error(validate_keyed(data))
})

test_that("an article address on two rows is rejected", {
  data <- iwa_keyed_dataset()
  data$paper_url[2] <- data$paper_url[1]
  expect_error(validate_keyed(data), "unique_paper_url")
})

test_that("a paperid that differs from the one in the address is rejected", {
  data <- iwa_keyed_dataset()
  data$paper_url[2] <- "https://iwaponline.com/ws/article/1/1/9/99/A-title"
  expect_error(validate_keyed(data), "paperid_in_paper_url.*2")
})

test_that("an address of another site is not read for a paperid", {
  data <- iwa_keyed_dataset()
  data$paper_url <- sprintf("https://example.org/article?id=%d", 7:9)
  expect_no_error(validate_keyed(data))
})
