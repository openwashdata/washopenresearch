# Dataset about data availability in the journal AQUA

AQUA - Water Infrastructure, Ecosystems and Society is an IWA journal.
Coverage starts in 1998, the first year in the journal's online archive.
The journal changed its title during this period; the dataset uses the
current title for every year. Updates are on hold since October 2026,
until IWA Publishing permits the client of this project. The dataset
holds the journal issues collected up to version 0.5.0. Scraped from
iwaponline.com by data-raw/iwa_scraping.R (#33).

## Usage

``` r
aqua
```

## Format

### `aqua`

A tibble with 1819 rows and 28 columns:

- paperid:

  ID number of the paper on the journal website

- volume:

  Volume number of the journal

- issue:

  Issue number of the journal; a combined issue (for example "5-6") has
  its first number, and a supplement issue (for example "S1") has no
  number and is missing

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
  there are multiple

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

  Website urls of the data named in the data availability statement,
  whether or not the place counts as a data repository (see das_type),
  separated by "; " when there are multiple

- keywords:

  Keywords of the paper, separated by "; "

- url_source:

  Publisher website of the paper

- doi:

  DOI of the paper. Collected by the R scraper; populated for every row

## Source

IWA Publishing, <https://iwaponline.com/aqua>. Collected from the
article pages by `data-raw/iwa_scraping.R`. The site was last accessed
before 5 October 2026.

## Examples

``` r
head(aqua)
#> # A tibble: 6 × 28
#>   paperid volume issue paper_url   journal title published_year is_supp num_supp
#>     <int>  <int> <int> <chr>       <chr>   <chr>          <int> <lgl>      <int>
#> 1   30454     47     1 https://iw… AQUA -… Resu…           1998 FALSE          0
#> 2   30460     47     1 https://iw… AQUA -… Mode…           1998 FALSE          0
#> 3   30455     47     1 https://iw… AQUA -… Effe…           1998 FALSE          0
#> 4   30456     47     1 https://iw… AQUA -… Gran…           1998 FALSE          0
#> 5   30457     47     1 https://iw… AQUA -… Turb…           1998 FALSE          0
#> 6   30458     47     1 https://iw… AQUA -… Effi…           1998 FALSE          0
#> # ℹ 19 more variables: supp_file_type <chr>, supp_url <chr>,
#> #   supp_has_data_file <lgl>, num_authors <int>, first_author_name <chr>,
#> #   first_author_affiliation <chr>, first_author_affiliation_country <chr>,
#> #   first_author_orcid <chr>, correspondence_author_name <chr>,
#> #   correspondence_author_affiliation <chr>,
#> #   correspondence_author_affiliation_country <chr>,
#> #   correspondence_author_orcid <chr>, has_das <lgl>, das <chr>, …

# Number of articles by type of data availability statement
table(aqua$das_type, useNA = "ifany")
#> 
#>                              in paper                            on request 
#>                                   421                                     7 
#>        available in online repository available online outside a repository 
#>                                     8                                    11 
#>                         not shareable                     no data generated 
#>                                    91                                     0 
#>                                  <NA> 
#>                                  1281 
```
