# Reading the full text of a PLOS Water article: supplementary files of the
# article itself, their file types, and evidence of shared code.

article <- function() {
  xml2::read_xml('<article xmlns:xlink="http://www.w3.org/1999/xlink">
    <front><article-meta>
      <article-id pub-id-type="doi">10.1371/journal.pwat.0000001</article-id>
      <custom-meta-group><custom-meta id="data-availability"><meta-value>Data are on Zenodo. The R scripts are available at https://github.com/a/b.</meta-value></custom-meta></custom-meta-group>
    </article-meta></front>
    <body><sec><p>Samples had a QR code. All analysis code is provided in the Supporting Information.</p>
      <supplementary-material mimetype="application/zip"><caption><p>Lines (blue) show the mean. (XLSX)</p></caption></supplementary-material>
      <supplementary-material mimetype="text/plain"><caption><p>Analysis script. (R)</p></caption></supplementary-material>
    </sec></body>
    <sub-article article-type="author-comment"><body>
      <supplementary-material mimetype="application/pdf"><caption><p>Submitted filename: Response to Reviewers.pdf</p></caption></supplementary-material>
    </body></sub-article>
  </article>')
}

test_that("attachments of the peer review history are no supplementary files", {
  expect_length(article_supp_nodes(article()), 2)
})

test_that("only the closing bracket of a caption is the file type", {
  expect_equal(caption_file_type("Lines (blue) show the mean. (XLSX)"), "xlsx")
  expect_equal(caption_file_type("Lines (blue) show the mean.", "image/tiff"), "tiff")
  expect_equal(caption_file_type("No type here."), NA_character_)
})

test_that("links to code hosting platforms are found once, without scheme", {
  expect_equal(
    code_host_links("See https://github.com/A/b.git and http://GitHub.com/a/b. Data: https://zenodo.org/records/1"),
    "github.com/a/b"
  )
})

test_that("a sentence counts when it names code and a place or availability", {
  expect_length(code_sentences("The R scripts are available at https://osf.io/abc12."), 1)
  expect_length(code_sentences("We wrote a script for the analysis."), 0)
  expect_length(code_sentences("Each sample had a QR code available on the bottle."), 0)
  expect_length(code_sentences("Interviews were coded and codes were assigned to themes available in S1."), 0)
})

test_that("the place of a sentence gives level and link", {
  expect_equal(
    code_place("The R scripts are at https://doi.org/10.5281/zenodo.1."),
    list(level = "in repository with DOI", url = "https://doi.org/10.5281/zenodo.1")
  )
  expect_equal(
    code_place("Data: https://example.org/x; code: https://github.com/a/b."),
    list(level = "on hosting platform", url = "https://github.com/a/b")
  )
  expect_equal(code_place("The code is in S2 File.")$level, "in supplement")
  expect_equal(code_place("Code is available upon request.")$level, "on request")
  expect_equal(code_place("We wrote code.")$level, NA_character_)
})

test_that("the most open place decides, and the source is recorded", {
  both <- classify_code(
    "Scripts are on GitHub at https://github.com/a/b.",
    "The code is archived at https://doi.org/10.5281/zenodo.1."
  )
  expect_equal(both$code_type, "in repository with DOI")
  expect_equal(both$code_url, "https://doi.org/10.5281/zenodo.1")
  expect_equal(both$code_source, "both")
  expect_equal(classify_code(character(), "Code is available on request.")$code_source, "text")
  expect_equal(classify_code(character(), character(), 1L)$code_type, "in supplement")
  none <- classify_code(character(), character())
  expect_equal(none$code_type, "nothing stated")
  expect_equal(none$code_source, NA_character_)
})

test_that("one article gives one row with its evidence", {
  row <- scan_article(article())
  expect_equal(row$doi, "10.1371/journal.pwat.0000001")
  expect_equal(row$code_type, "on hosting platform")
  expect_equal(row$code_url, "https://github.com/a/b")
  expect_equal(row$code_source, "both")
  expect_equal(row$supp_code_files, 1L)
  expect_equal(row$code_host_links, "github.com/a/b")
})
