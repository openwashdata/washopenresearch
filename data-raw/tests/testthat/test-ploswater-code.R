# code_type, code_url and code_source of ploswater: the scan, the decision
# sheet, and the checks that stop the build.

code_articles <- function() {
  tibble::tibble(
    doi = c("10.1371/journal.pwat.0000001", "10.1371/journal.pwat.0000002"),
    accessible_data_in_das = c(TRUE, NA)
  )
}

write_scan <- function(lines, env = parent.frame()) {
  path <- withr::local_tempfile(fileext = ".csv", .local_envir = env)
  writeLines(c(
    "doi,code_type,code_url,code_source,supp_code_files,code_host_links,statement_sentences,text_sentences",
    lines
  ), path)
  path
}

write_code_fixes <- function(lines = character(), env = parent.frame()) {
  path <- withr::local_tempfile(fileext = ".csv", .local_envir = env)
  writeLines(c("doi,code_type,code_url,code_source,reason", lines), path)
  path
}

full_scan <- function(env = parent.frame()) {
  write_scan(c(
    "10.1371/journal.pwat.0000001,on hosting platform,https://github.com/a/b,statement,0,github.com/a/b,Code is at GitHub.,",
    "10.1371/journal.pwat.0000002,nothing stated,,,0,,,"
  ), env)
}

test_that("the scan gives the three variables with the shared levels", {
  built <- add_code(code_articles(), full_scan(), write_code_fixes())
  expect_equal(names(built), c("doi", "accessible_data_in_das", "code_type", "code_url", "code_source"))
  expect_equal(levels(built$code_type), code_type_levels())
  expect_equal(as.character(built$code_type), c("on hosting platform", "nothing stated"))
  expect_equal(built$code_source, c("statement", NA))
})

test_that("a decision replaces level, link and source", {
  fixes <- write_code_fixes(c(
    "10.1371/journal.pwat.0000001,nothing stated,,,the link is a tool the authors used",
    "10.1371/journal.pwat.0000002,on request,,text,the methods offer the code on request"
  ))
  built <- add_code(code_articles(), full_scan(), fixes)
  expect_equal(as.character(built$code_type), c("nothing stated", "on request"))
  expect_equal(built$code_url, c(NA_character_, NA_character_))
  expect_equal(built$code_source, c(NA, "text"))
})

test_that("an article that was not scanned stops the build", {
  scan <- write_scan("10.1371/journal.pwat.0000001,nothing stated,,,0,,,")
  expect_error(add_code(code_articles(), scan, write_code_fixes()), "no row for 1 article")
})

test_that("a sheet with a mistake stops the build", {
  bad <- function(line) add_code(code_articles(), full_scan(), write_code_fixes(line))
  expect_error(bad("10.1371/journal.pwat.0000001,shared,,,x"), "outside the levels")
  expect_error(bad("10.1371/journal.pwat.0000001,on request,,text,"), "without a reason")
  expect_error(bad("10.1371/journal.pwat.0000001,nothing stated,,text,x"), "beside")
  expect_error(bad("10.1371/journal.pwat.0000001,on request,,,x"), "without a code_source")
  expect_error(bad("10.1371/journal.pwat.0000009,on request,,text,x"))
})
