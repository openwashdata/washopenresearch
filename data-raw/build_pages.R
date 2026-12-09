# Build the two pages that are written from Quarto sources:
#
#   README.qmd -> README.md   the page GitHub shows
#   index.qmd  -> index.md    the home page of the package site (pkgdown
#                             takes index.md before README.md)
#
# Both include the text and the chart code in man/fragments/, so nothing is
# written twice. The run also writes the files the pages point to: the
# static chart (man/figures/), the interactive chart (pkgdown/assets/) and
# the reference as a BibTeX file (pkgdown/assets/washopenresearch.bib).
#
# Run from the package root:
#   Rscript data-raw/build_pages.R
#
# Quarto is taken from QUARTO_PATH, the shell path or the copy bundled with
# RStudio.

if (is.null(quarto::quarto_path())) {
  bundled <- "/Applications/RStudio.app/Contents/Resources/app/quarto/bin/quarto"
  if (!file.exists(bundled)) stop("Quarto not found; set QUARTO_PATH.", call. = FALSE)
  Sys.setenv(QUARTO_PATH = bundled)
}

# The reference without the abstract, for a reference manager.
cite <- utils::readCitationFile("inst/CITATION", meta = list(Encoding = "UTF-8"))[[1]]
cite$abstract <- NULL
writeLines(
  enc2utf8(format(cite, style = "bibtex")),
  "pkgdown/assets/washopenresearch.bib",
  useBytes = TRUE
)

for (page in c("README.qmd", "index.qmd")) {
  quarto::quarto_render(page, quiet = TRUE)
  message("built ", sub("qmd$", "md", page))
}
