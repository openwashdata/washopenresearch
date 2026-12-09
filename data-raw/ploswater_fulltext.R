# Scan the kept full text of PLOS Water (data-raw/ploswater-xml/).
#
# Two things come from the XML of every article in data-raw/ploswater.csv:
#
# 1. The supplementary files of the article itself (is_supp, num_supp,
#    supp_file_type, supp_url). The values in the raw snapshot are compared
#    with the XML and corrected where they differ, so that a change to the
#    rules in data-raw/pipeline/ploswater_fulltext.R reaches the articles
#    downloaded before it.
# 2. The evidence that analysis code is shared, one row per article, in
#    data-raw/ploswater-code-scan.csv. It is evidence for a reader and no
#    classification: sentences that name code and a place, links to code
#    hosting platforms, supplementary files that are code.
#
# No request is made. The script stops when an article has no XML on disk
# (run data-raw/ploswater_xml.R). The monthly update runs it after the
# scraper (data-raw/update_sources.R).
#
# Run from the package root: Rscript data-raw/ploswater_fulltext.R

suppressMessages(source("data-raw/ploswater.R"))

CODE_SCAN <- "data-raw/ploswater-code-scan.csv"

scan_fulltext <- function(raw_path = "data-raw/ploswater.csv",
                          xml_dir = XML_DIR, scan_path = CODE_SCAN) {
  snapshot <- read_snapshot(raw_path)
  files <- file.path(xml_dir, paste0(sub("^.*/", "", snapshot$doi), ".xml"))
  missing <- snapshot$doi[!file.exists(files)]
  if (length(missing) > 0) {
    stop(length(missing), " article(s) have no XML in ", xml_dir, ", first: ",
         missing[[1]], ". Run data-raw/ploswater_xml.R.", call. = FALSE)
  }
  supp <- list()
  scan <- list()
  for (i in seq_along(files)) {
    xml <- read_xml(files[[i]])
    row <- scan_article(xml)
    if (!identical(row$doi, snapshot$doi[[i]])) {
      stop(files[[i]], " holds ", row$doi, ", not ", snapshot$doi[[i]], call. = FALSE)
    }
    scan[[i]] <- row
    supp[[i]] <- as_snapshot_text(as_tibble(parse_supp(xml)))
  }
  supp <- list_rbind(supp)
  changed <- 0
  for (column in names(supp)) {
    differs <- !mapply(identical, snapshot[[column]], supp[[column]])
    changed <- max(changed, sum(differs))
    snapshot[[column]] <- supp[[column]]
  }
  if (changed > 0) {
    write_snapshot(snapshot, raw_path)
    message("supplementary files corrected for ", changed, " article(s) in ", raw_path)
  } else {
    message("supplementary files in ", raw_path, " agree with the XML")
  }
  scan <- list_rbind(scan)
  readr::write_csv(scan, scan_path, na = "")
  message(nrow(scan), " articles scanned for code:")
  print(table(factor(scan$code_type, levels = code_type_levels())))
  invisible(scan)
}

if (sys.nframe() == 0 && !interactive()) {
  scan_fulltext()
}
