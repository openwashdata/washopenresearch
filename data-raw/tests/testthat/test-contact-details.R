# Phone and fax numbers are removed from text before a dataset is written:
# the tail of contact details after an affiliation is cut, and a number
# inside a statement is masked. Every number in this file is made up.

test_that("the contact tail of an affiliation is cut", {
  expect_equal(
    strip_affiliation_contact(c(
      "Dept. of Chemistry, Some University, Pretoria 0002, South Africa Tel.: +99 12 345 6789 Fax: +99 12 345 6780 E-mail:",
      "Some Institute, 78230 Le Pecq, France Tel: +99 (0) 1 23 45 67 89 Fax : +99 (0) 1 23 45 6780",
      "Some University, Istanbul, Turkey Phone/Fax: (+99) 216-1234567 Email:",
      "Some Centre, Cranfield, MK43 0AL, UK Fax: +99 (0)1234 567890"
    )),
    c(
      "Dept. of Chemistry, Some University, Pretoria 0002, South Africa",
      "Some Institute, 78230 Le Pecq, France",
      "Some University, Istanbul, Turkey",
      "Some Centre, Cranfield, MK43 0AL, UK"
    )
  )
})

test_that("the empty email label goes, with its bracket", {
  expect_equal(
    strip_affiliation_contact(c(
      "Some University, Antalya, Turkey E-mail:",
      "Some University, Seoul, Korea. (E-mail: ",
      "Some Institute, Seoul, 130-650, Korea, (E-mail: ",
      "Some University, ChinaE-mail: [email removed]@example.org",
      "Some University, Leiria, Portugal (E-mails:"
    )),
    c(
      "Some University, Antalya, Turkey",
      "Some University, Seoul, Korea.",
      "Some Institute, Seoul, 130-650, Korea",
      "Some University, China",
      "Some University, Leiria, Portugal"
    )
  )
})

test_that("a number without a label is removed and the rest stays", {
  expect_equal(
    strip_affiliation_contact(c(
      "Some University, P.O. Box: 484, 00991234567890, Babol, Iran",
      "Some Office, Norman, OK 73019, 555-010-0100, US",
      "Some Company, Tempe, AZ 85282 (555) 010-0100"
    )),
    c(
      "Some University, P.O. Box: 484, Babol, Iran",
      "Some Office, Norman, OK 73019, US",
      "Some Company, Tempe, AZ 85282"
    )
  )
})

test_that("an affiliation without contact details is left as it is", {
  untouched <- c(
    "School of Mechanical Engineering, Tel-Aviv University, Tel Aviv, 69978, Israel",
    "Some Institute, Incheon 404-170, South Korea",
    "Hokkaido University, N13 W8 Sapporo 060-8628, Japan.",
    "Division of Parasitic Diseases, 4770 Buford Highway, Mail Stop F-36, Atlanta, GA 30341-3724, USA",
    NA
  )
  expect_identical(strip_affiliation_contact(untouched), untouched)
})

test_that("a value of contact details only becomes NA", {
  expect_identical(
    strip_affiliation_contact(c("Fax: +99 123456789", "E-mail:")),
    c(NA_character_, NA_character_)
  )
})

test_that("a number inside a statement is masked and the sentence kept", {
  expect_equal(
    redact_phone_numbers(c(
      "The committee can be contacted at Tel: +99-48-543-0000, Fax: +99-48-542-0000.",
      "Contact the department (Phone number: 1-800-555-0100 (ext. 0002)) for access.",
      "The distributor is: (555) 010-0100 (phone); (555) 010-0101 (fax).",
      "Email the office or phone: +9 (555) 010-0100. It is a public agency."
    )),
    c(
      "The committee can be contacted at Tel: [phone removed], Fax: [phone removed].",
      "Contact the department (Phone number: [phone removed]) for access.",
      "The distributor is: [phone removed] (phone); [phone removed] (fax).",
      "Email the office or phone: [phone removed]. It is a public agency."
    )
  )
})

test_that("a statement without a number is left as it is", {
  untouched <- c(
    "Data are available at https://doi.org/10.5281/zenodo.1234567.",
    "Sequences are deposited under accession PRJNA1234567.",
    "The survey covered 1,234,567 households in 2019-2020.",
    NA
  )
  expect_identical(redact_phone_numbers(untouched), untouched)
})

test_that("the dataset function cleans affiliations and statements only", {
  data <- tibble::tibble(
    first_author_affiliation = "Some University, Turkey E-mail:",
    correspondence_author_affiliation = "Some University, UK Fax: +99 (0)1234 567890",
    first_author_orcid = "0000-0002-1825-0097",
    das = "Contact the ministry, Tel: +99 417 889 000.",
    paper_url = "https://example.org/article/1/2/3"
  )
  cleaned <- remove_contact_details(data)
  expect_equal(cleaned$first_author_affiliation, "Some University, Turkey")
  expect_equal(cleaned$correspondence_author_affiliation, "Some University, UK")
  expect_equal(cleaned$das, "Contact the ministry, Tel: [phone removed].")
  expect_identical(cleaned$first_author_orcid, data$first_author_orcid)
  expect_identical(cleaned$paper_url, data$paper_url)
})
