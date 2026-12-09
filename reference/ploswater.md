# Dataset about data availability in PLOS Water

Article metadata for all articles published in PLOS Water since its
first volume (2022), collected through the public PLOS search API and
each article's JATS XML. Data availability statements are mandatory at
PLOS, so `has_das` is TRUE for research articles throughout; the
interesting variation lies in `das_type`, `das_repo_url`, and
`das_repo_name`. All article types are included; use `article_type` to
restrict to research articles.

## Usage

``` r
ploswater
```

## Format

### `ploswater`

A tibble with 486 rows and 36 columns:

- paperid:

  DOI of the paper, identical to the doi variable

- volume:

  Volume number of the journal; volume 1 is 2022

- issue:

  Issue number of the journal

- paper_url:

  Official website url of the paper

- journal:

  Full name of the journal

- title:

  Title of the paper

- published_year:

  Year of publication

- is_supp:

  Whether the paper has supplementary materials

- num_supp:

  Number of supplementary material files

- supp_file_type:

  File types of the supplementary materials, separated by "; " when
  there are multiple

- supp_url:

  Website urls of the supplementary materials, separated by "; " when
  there are multiple. These links are stable download endpoints, they do
  not expire.

- supp_has_data_file:

  Whether the supplementary materials include a data file, judged by
  file type (xlsx, xls, ods, csv, tsv, dta, sav, rds, rda, json, xml,
  txt, asc, dat, kml, shp, nc, zip, gz, rar, 7z): TRUE when at least one
  file has such a type, FALSE when the paper has supplementary materials
  and none has, missing when the paper has no supplementary materials.
  The variable does not say what a file holds

- num_authors:

  Number of the authors

- first_author_name:

  Name of the first author

- first_author_affiliation:

  Academic affiliation of the first author

- first_author_affiliation_country:

  Country of the first author parsed from first_author_affiliation,
  encoded with United Nations names

- first_author_orcid:

  ORCID of the first author

- correspondence_author_name:

  Name of the correspondence author

- correspondence_author_affiliation:

  Academic affiliation of the correspondence author

- correspondence_author_affiliation_country:

  Country of the correspondence author parsed from
  correspondence_author_affiliation, encoded with United Nations names

- correspondence_author_orcid:

  ORCID of the correspondence author

- has_das:

  Whether the paper has a data availability statement

- das:

  Original data availability statement of the paper. NA if it does not
  have a data availability statement.

- das_type:

  Type of the data availability statement, one of six levels: "in paper"
  (data in full paper scope like supplementary material or appendix or
  main content), "on request" (data available on request to the
  authors), "available in online repository" (the authors deposited the
  data of the study in a data repository), "available online outside a
  repository" (data are online in a place that is no such deposit, which
  covers the authors' own data outside a data repository, like a code
  hosting platform or a file sharing link, and public third party
  sources the authors did not deposit to, like portals of governments,
  agencies and survey programmes), "not shareable" (data is not
  shareable), "no data generated" (the study produced no datasets). NA
  if the paper has no data availability statement, or if its statement
  fits none of the six levels.

- das_repo_url:

  Website urls and dataset DOIs mentioned in the data availability
  statement, whether or not the place counts as a data repository (see
  das_type), separated by "; " when there are multiple

- das_repo_name:

  Platforms recognized behind das_repo_url (e.g. zenodo, dryad,
  figshare, osf, github, dataverse), whether or not the platform counts
  as a data repository (see das_type), separated by "; " when there are
  multiple

- accessible_data_url:

  Link behind the button "Accessible Data" on the article page of the
  journal, read from the page on the date in
  data-raw/ploswater-accessible-data.csv. Missing when the article page
  has no button. The button marks a link to a place online; it does not
  say that the data of the study are there

- accessible_data_in_das:

  Whether accessible_data_url appears in the data availability statement
  (das). A link with a DOI is compared as a DOI and a link to an NCBI
  BioProject by its accession. Missing when the article page has no
  button

- code_type:

  Whether and where the article shares analysis code, read from the data
  availability statement and the full text: in repository with DOI, on
  hosting platform, in supplement, on request, nothing stated. Where an
  article names several places, the most open one decides. "nothing
  stated" means that the article names no shared code; it does not say
  that no code exists

- code_url:

  Link in the sentence that sets code_type. Missing when the sentence
  gives no link and when code_type is "nothing stated"

- code_source:

  Where the article names the shared code: statement (the data
  availability statement), text (the full text or the supplementary
  files), or both. Missing when code_type is "nothing stated"

- keywords:

  Subject terms of the paper from the PLOS search API, separated by ";
  ". PLOS Water articles carry no author keywords in their XML.

- url_source:

  Publisher website of the paper

- doi:

  DOI of the paper

- article_type:

  Article type, e.g. "Research Article", "Opinion", "Review"

- publication_date:

  Date of publication (ISO 8601)

## Source

PLOS, <https://journals.plos.org/water/>. Collected through the PLOS
search API (<https://api.plos.org>) and the JATS XML of each article by
`data-raw/ploswater.R`. `data-raw/update-log.csv` records the date of
each update.

## Details

The dataset is updated monthly. Each data release adds the articles
published since the last one.

## Examples

``` r
head(ploswater)
#> # A tibble: 6 × 36
#>   paperid   volume issue paper_url journal title published_year is_supp num_supp
#>   <chr>      <int> <int> <chr>     <chr>   <chr>          <int> <lgl>      <int>
#> 1 10.1371/…      1    12 https://… PLOS W… Wate…           2022 FALSE          0
#> 2 10.1371/…      2     1 https://… PLOS W… Unde…           2023 TRUE           2
#> 3 10.1371/…      2     1 https://… PLOS W… Issu…           2023 FALSE          0
#> 4 10.1371/…      2     1 https://… PLOS W… Spat…           2023 TRUE           1
#> 5 10.1371/…      1    12 https://… PLOS W… Impr…           2022 FALSE          0
#> 6 10.1371/…      2     3 https://… PLOS W… Envi…           2023 FALSE          0
#> # ℹ 27 more variables: supp_file_type <chr>, supp_url <chr>,
#> #   supp_has_data_file <lgl>, num_authors <int>, first_author_name <chr>,
#> #   first_author_affiliation <chr>, first_author_affiliation_country <chr>,
#> #   first_author_orcid <chr>, correspondence_author_name <chr>,
#> #   correspondence_author_affiliation <chr>,
#> #   correspondence_author_affiliation_country <chr>,
#> #   correspondence_author_orcid <chr>, has_das <lgl>, das <chr>, …

# Number of articles by type of data availability statement
table(ploswater$das_type, useNA = "ifany")
#> 
#>                              in paper                            on request 
#>                                   148                                     9 
#>        available in online repository available online outside a repository 
#>                                   140                                    48 
#>                         not shareable                     no data generated 
#>                                    15                                     5 
#>                                  <NA> 
#>                                   121 
```
