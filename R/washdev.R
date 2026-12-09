#' Dataset about data availability in the Journal of Water, Sanitation and Hygiene for Development
#'
#' All articles of the Journal of Water, Sanitation and Hygiene for Development, an IWA journal, from its first volume in 2011.
#' Updates are on hold since October 2026, until IWA Publishing permits the client of this project. The dataset holds the journal issues collected up to version 0.5.0.
#' Scraped from iwaponline.com by data-raw/iwa_scraping.R.
#'
#' @format ## `washdev`
#'
#' A tibble with `r nrow(washopenresearch::washdev)` rows and
#' `r ncol(washopenresearch::washdev)` columns:
#'
#' \describe{
#'   \item{paperid}{ID number of the paper on the journal website}
#'   \item{volume}{Volume number of the journal}
#'   \item{issue}{Issue number of the journal; a combined issue (for example "5-6") has its first number, and a supplement issue (for example "S1") has no number and is missing}
#'   \item{paper_url}{Official website url of the paper}
#'   \item{journal}{Full name of the journal}
#'   \item{title}{Title of the paper}
#'   \item{published_year}{Year of publication}
#'   \item{is_supp}{Whether the paper has supplementary materials}
#'   \item{num_supp}{Number of supplementary material files}
#'   \item{supp_file_type}{File types of the supplementary materials, separated by "; " when there are multiple}
#'   \item{supp_url}{Website urls of the supplementary materials, separated by "; " when there are multiple}
#'   \item{supp_has_data_file}{Whether the supplementary materials include a data file, judged by file type (xlsx, xls, ods, csv, tsv, dta, sav, rds, rda, json, xml, txt, asc, dat, kml, shp, nc, zip, gz, rar, 7z): TRUE when at least one file has such a type, FALSE when the paper has supplementary materials and none has, missing when the paper has no supplementary materials. The variable does not say what a file holds}
#'   \item{num_authors}{Number of the authors}
#'   \item{first_author_name}{Name of the first author}
#'   \item{first_author_affiliation}{Academic affiliation of the first author}
#'   \item{first_author_affiliation_country}{Country of the first author parsed from first_author_affiliation, encoded with United Nations names}
#'   \item{first_author_orcid}{ORCID of the first author}
#'   \item{correspondence_author_name}{Name of the correspondence author}
#'   \item{correspondence_author_affiliation}{Academic affiliation of the correspondence author}
#'   \item{correspondence_author_affiliation_country}{Country of the correspondence author parsed from correspondence_author_affiliation, encoded with United Nations names}
#'   \item{correspondence_author_orcid}{ORCID of the correspondence author}
#'   \item{has_das}{Whether the paper has a data availability statement}
#'   \item{das}{Original data availability statement of the paper.  NA if it does not have a data availability statement.}
#'   \item{das_type}{Type of the data availability statement, one of six levels: "in paper" (data in full paper scope like supplementary material or appendix or main content), "on request" (data available on request to the authors), "available in online repository" (the authors deposited the data of the study in a data repository), "available online outside a repository" (data are online in a place that is no such deposit, which covers the authors' own data outside a data repository, like a code hosting platform or a file sharing link, and public third party sources the authors did not deposit to, like portals of governments, agencies and survey programmes), "not shareable" (data is not shareable), "no data generated" (the study produced no datasets). NA if the paper has no data availability statement, or if its statement fits none of the six levels.}
#'   \item{das_repo_url}{Website urls of the data named in the data availability statement, whether or not the place counts as a data repository (see das_type), separated by "; " when there are multiple}
#'   \item{keywords}{Keywords of the paper, separated by "; "}
#'   \item{url_source}{Publisher website of the paper}
#'   \item{doi}{DOI of the paper. Collected by the R scraper for recent articles and backfilled via Crossref for legacy rows (issue #20); NA where no Crossref match was found.}
#' }
#'
#' @source IWA Publishing, <https://iwaponline.com/washdev>. Collected from the
#'   article pages by `data-raw/iwa_scraping.R`. The site was last accessed
#'   before 5 October 2026.
#'
#' @examples
#' head(washdev)
#'
#' # Number of articles by type of data availability statement
#' table(washdev$das_type, useNA = "ifany")
"washdev"
