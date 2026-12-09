# washopenresearch

washopenresearch is an R data package about data sharing in water,
sanitation and hygiene (WASH) research. For each published article, it
records whether and how the authors made their data available. The
current version contains five datasets from the following sources:

- `washdev`: Open access journal [*Journal of Water, Sanitation and
  Hygiene for Development*](https://iwaponline.com/washdev)
- `ws`: Journal [*Water Supply*](https://iwaponline.com/ws)
- `jwh`: Journal [*Journal of Water and
  Health*](https://iwaponline.com/jwh)
- `aqua`: Journal [*AQUA - Water Infrastructure, Ecosystems and
  Society*](https://iwaponline.com/aqua)
- `ploswater`: Open access journal [*PLOS
  Water*](https://journals.plos.org/water/)

![Horizontal stacked bar chart, one bar per journal, of the types of
data availability statement in articles published since 2021. In PLOS
Water 38 percent of the statements name data in an online repository; in
the four IWA journals it is 2 to 4 percent, and two thirds or more say
that the data are in the
paper.](reference/figures/README-das_repository_share-1.png)

Since 2021 almost every article in these journals has a data
availability statement. In the four IWA journals, fewer than 1 in 20 of
these statements name data in an online repository, and two thirds or
more say that the data are in the paper. The groups are the levels of
`das_type`; “other” holds the statements “on request”, “no data
generated” and those that fit no level.

Up to version 0.6.0 the package also held the two small datasets
`uncnewsletter` and `datapapers`. They were removed after that version
and stay available in the release
<https://github.com/openwashdata/washopenresearch/releases/tag/v0.6.0>.

## Installation

You can install the development version of washopenresearch from
[GitHub](https://github.com/) with:

``` r

# install.packages("devtools")
devtools::install_github("openwashdata/washopenresearch")
```

Alternatively, you can download the individual datasets as a CSV or XLSX
file from the table below.

| dataset | CSV | XLSX |
|:---|:---|:---|
| washdev | [Download CSV](https://github.com/openwashdata/washopenresearch/raw/main/inst/extdata/washdev.csv) | [Download XLSX](https://github.com/openwashdata/washopenresearch/raw/main/inst/extdata/washdev.xlsx) |
| ploswater | [Download CSV](https://github.com/openwashdata/washopenresearch/raw/main/inst/extdata/ploswater.csv) | [Download XLSX](https://github.com/openwashdata/washopenresearch/raw/main/inst/extdata/ploswater.xlsx) |
| ws | [Download CSV](https://github.com/openwashdata/washopenresearch/raw/main/inst/extdata/ws.csv) | [Download XLSX](https://github.com/openwashdata/washopenresearch/raw/main/inst/extdata/ws.xlsx) |
| jwh | [Download CSV](https://github.com/openwashdata/washopenresearch/raw/main/inst/extdata/jwh.csv) | [Download XLSX](https://github.com/openwashdata/washopenresearch/raw/main/inst/extdata/jwh.xlsx) |
| aqua | [Download CSV](https://github.com/openwashdata/washopenresearch/raw/main/inst/extdata/aqua.csv) | [Download XLSX](https://github.com/openwashdata/washopenresearch/raw/main/inst/extdata/aqua.xlsx) |

## Data

The package provides access to five datasets `washdev`, `ws`, `jwh`,
`aqua`, and `ploswater`. Each dataset collects information on scientific
articles about (1) article metadata (e.g. title, first author,
correspondence author), (2) supplementary material information, (3) data
availability statement, and (4) semantic information (e.g. keywords).
`ploswater` also records (5) whether and where the authors shared their
code (`code_type`, `code_url`, `code_source`).

Author email addresses were removed in version 0.4.0, and the phone and
fax numbers that older articles print after an affiliation in version
1.0.0. They are personal data, and the research questions this package
serves use author country, data availability statement type, keywords
and supplementary counts rather than contact details. Author names,
affiliations and ORCIDs are kept, since ORCIDs are persistent public
identifiers built for attribution.

``` r

library(washopenresearch)
```

### Coverage and updates

`ploswater` is updated monthly: each data release adds the articles
published since the last one. The four datasets of the IWA journals
(`washdev`, `ws`, `jwh`, `aqua`) are on hold since October 2026. The
journal site refuses the client of this project since it identifies
itself, and a request to IWA Publishing for access is in preparation.
Until access is settled, these datasets hold the journal issues of
version 0.5.0. The table shows what each dataset covers in this version.

| Dataset | Updates | Articles | Years | Latest issue |
|:---|:---|---:|:---|:---|
| `washdev` | on hold | 1,173 | 2011 to 2026 | Vol. 16 Issue 6 |
| `ws` | on hold | 4,884 | 2001 to 2026 | Vol. 26 Issue 6 |
| `jwh` | on hold | 2,013 | 2003 to 2026 | Vol. 24 Issue 6 |
| `aqua` | on hold | 1,819 | 1998 to 2026 | Vol. 75 Issue 6 |
| `ploswater` | monthly | 486 | 2022 to 2026 | Vol. 5 Issue 12, published up to 2026-12-02 |

### washdev

The dataset `washdev` contains data on open access articles of the
*Journal of Water, Sanitation & Hygiene for Development* (Vol. 1 Issue 1
to Vol. 16 Issue 6). It has 1173 observations from March 2011 to 2026.

``` r

washdev |> 
  head(3) |> 
  gt::gt() |>
  gt::as_raw_html()
```

| paperid | volume | issue | paper_url | journal | title | published_year | is_supp | num_supp | supp_file_type | supp_url | supp_has_data_file | num_authors | first_author_name | first_author_affiliation | first_author_affiliation_country | first_author_orcid | correspondence_author_name | correspondence_author_affiliation | correspondence_author_affiliation_country | correspondence_author_orcid | has_das | das | das_type | das_repo_url | keywords | doi | url_source |
|---:|---:|---:|:---|:---|:---|---:|:--:|---:|:---|:---|:--:|---:|:---|:---|:---|:---|:---|:---|:---|:---|:--:|:---|:--:|:---|:---|:---|:---|
| 28742 | 1 | 1 | <https://iwaponline.com/washdev/article/1/1/1/28742/Editorial> | Journal of Water, Sanitation & Hygiene for Development | Editorial | 2011 | FALSE | 0 | NA | NA | NA | 6 | Jamie Bartram | Journal of Water, Sanitation and Hygiene for Development | NA | NA | NA | NA | NA | NA | FALSE | NA | NA | NA | NA | 10.2166/washdev.2011.0001 | iwaponline.com |
| 28745 | 1 | 1 | <https://iwaponline.com/washdev/article/1/1/3/28745/The-sanitation-ladder-a-need-for-a-revamp> | Journal of Water, Sanitation & Hygiene for Development | The sanitation ladder – a need for a revamp? | 2011 | FALSE | 0 | NA | NA | NA | 5 | E. Kvarnström | Stockholm Environment Institute, Kräftriket 2B, SE-10691 Stockholm, Sweden | Sweden | NA | E. Kvarnström | Stockholm Environment Institute, Kräftriket 2B, SE-10691 Stockholm, Sweden | Sweden | NA | FALSE | NA | NA | NA | function-based; sanitation technologies; sustainability; the sanitation ladder | 10.2166/washdev.2011.014 | iwaponline.com |
| 28743 | 1 | 1 | <https://iwaponline.com/washdev/article/1/1/13/28743/Vertical-flow-constructed-wetlands-as-an-emerging> | Journal of Water, Sanitation & Hygiene for Development | Vertical-flow constructed wetlands as an emerging solution for faecal sludge dewatering in developing countries | 2011 | FALSE | 0 | NA | NA | NA | 6 | I. M. Kengne | Laboratory of Plant Biotechnology and Environment, Faculty of Science, University Yaoundé I, PO Box 812, Yaoundé, Cameroon | Cameroon | NA | E. Soh Kengne | Laboratory of Plant Biotechnology and Environment, Faculty of Science, University Yaoundé I, PO Box 812, Yaoundé, Cameroon | Cameroon | NA | FALSE | NA | NA | NA | biosolid accumulation; Cyperus papyrus; Echinochloa pyramidalis; faecal sludge dewatering; pollutant removal efficiencies; vertical-flow constructed wetlands | 10.2166/washdev.2011.001 | iwaponline.com |

For an overview of the variable names, see the following table.

| variable_name | variable_type | description |
|:---|:---|:---|
| paperid | integer | ID number of the paper on the journal website |
| volume | integer | Volume number of the journal |
| issue | integer | Issue number of the journal; a combined issue (for example “5-6”) has its first number, and a supplement issue (for example “S1”) has no number and is missing |
| paper_url | character | Official website url of the paper |
| journal | character | Full name of the journal |
| title | character | Title of the paper |
| published_year | integer | Year of publication |
| is_supp | logical | Whether the paper has supplementary materials |
| num_supp | integer | Number of supplementary material files |
| supp_file_type | character | File types of the supplementary materials separated by a semicolon when there are multiple |
| supp_url | character | Website urls of the supplementary materials separated by a semicolon when there are multiple |
| supp_has_data_file | logical | Whether the supplementary materials include a data file, judged by file type (xlsx, xls, ods, csv, tsv, dta, sav, rds, rda, json, xml, txt, asc, dat, kml, shp, nc, zip, gz, rar, 7z): TRUE when at least one file has such a type, FALSE when the paper has supplementary materials and none has, missing when the paper has no supplementary materials. The variable does not say what a file holds |
| num_authors | integer | Number of the authors |
| first_author_name | character | Name of the first author |
| first_author_affiliation | character | Academic affiliation of the first author |
| first_author_affiliation_country | character | Country of the first author parsed from first_author_affiliation variable encoded with United Nations names |
| first_author_orcid | character | ORCID of the first author |
| correspondence_author_name | character | Name of the correspondence author |
| correspondence_author_affiliation | character | Academic affiliation of the correspondence author |
| correspondence_author_affiliation_country | character | Country of the correspondence author parsed from correspondence_author_affiliation variable encoded with United Nations names |
| correspondence_author_orcid | character | ORCID of the correspondence author |
| has_das | logical | Whether the paper has a data availability statement |
| das | character | Original data availability statement of the paper. NA if it does not have a data availability statement. |
| das_type | factor | Type of the data availability statement, one of six levels: “in paper” (data in full paper scope like supplementary material or appendix or main content), “on request” (data available on request to the authors), “available in online repository” (the authors deposited the data of the study in a data repository), “available online outside a repository” (data are online in a place that is no such deposit, which covers the authors’ own data outside a data repository, like a code hosting platform or a file sharing link, and public third party sources the authors did not deposit to, like portals of governments, agencies and survey programmes), “not shareable” (data is not shareable), “no data generated” (the study produced no datasets). NA if the paper has no data availability statement, or if its statement fits none of the six levels. |
| das_repo_url | character | Website urls of the data named in the data availability statement, whether or not the place counts as a data repository (see das_type), separated by a semicolon when there are multiple |
| keywords | character | Keywords of the paper separated by a semicolon |
| url_source | character | Publisher website of the paper |
| doi | character | DOI of the paper. Collected by the R scraper for recent articles and backfilled via Crossref for legacy rows (issue \#20); NA where no Crossref match was found (see data-raw/washdev-doi-review.csv) |

### ws

The dataset `ws` contains data on all articles of the journal [*Water
Supply*](https://iwaponline.com/ws), collected with the same R scraper
as `washdev` and sharing its schema. It has 4884 observations from 2001
to 2026, the longest run in the package. Water Supply does not enforce a
data availability policy, so most articles carry no statement at all;
where one exists, `das_type` records what it claims.

``` r

ws |>
  head(3) |>
  gt::gt() |>
  gt::as_raw_html()
```

| paperid | volume | issue | paper_url | journal | title | published_year | is_supp | num_supp | supp_file_type | supp_url | supp_has_data_file | num_authors | first_author_name | first_author_affiliation | first_author_affiliation_country | first_author_orcid | correspondence_author_name | correspondence_author_affiliation | correspondence_author_affiliation_country | correspondence_author_orcid | has_das | das | das_type | das_repo_url | keywords | doi | url_source |
|---:|---:|---:|:---|:---|:---|---:|:--:|---:|:---|:---|:--:|---:|:---|:---|:---|:---|:---|:---|:---|:---|:--:|:---|:--:|:---|:---|:---|:---|
| 25410 | 1 | 1 | <https://iwaponline.com/ws/article/1/1/1/25410/Drinking-water-treatment-understanding-the> | Water Supply | Drinking water treatment - understanding the processes and meeting the challenges | 2001 | FALSE | 0 | NA | NA | NA | 1 | Don Bursill | Cooperative Research Centre for Water Quality and Treatment, Salisbury, South Australia | NA | NA | NA | NA | NA | NA | FALSE | NA | NA | NA | drinking water treatment; natural organic matter; membranes; activated carbon; MIEX® | 10.2166/ws.2001.0001 | iwaponline.com |
| 25440 | 1 | 1 | <https://iwaponline.com/ws/article/1/1/9/25440/Traditional-and-novel-reservoir-management> | Water Supply | Traditional and novel reservoir management techniques to enhance water quality for subsequent potable water treatment | 2001 | FALSE | 0 | NA | NA | NA | 4 | R. Bayley | Thames Water Utilities Limited, Water Supply Technical Services, Walton Advanced Water Treatment Works, Hurst Road, Walton-on-Thames, Surrey KT12 2EG, UK | United Kingdom of Great Britain and Northern Ireland | NA | NA | NA | NA | NA | FALSE | NA | NA | NA | algae; biomanipulation; Computational Fluid Dynamics; eutrophic; mixing; treatment | 10.2166/ws.2001.0002 | iwaponline.com |
| 25418 | 1 | 1 | <https://iwaponline.com/ws/article/1/1/17/25418/Artificial-mixing-to-reduce-growth-of-the-blue> | Water Supply | Artificial mixing to reduce growth of the blue-green alga Microcystis in Lake Nieuwe Meer, Amsterdam: an evaluation of 7 years of experience | 2001 | FALSE | 0 | NA | NA | NA | 4 | E. Jungo | Jungo Engineering Ltd., Schaffhauserstrasse 331, CH-8050 Zurich, Switzerland | Switzerland | NA | E. Jungo | Jungo Engineering Ltd., Schaffhauserstrasse 331, CH-8050 Zurich, Switzerland | Switzerland | NA | FALSE | NA | NA | NA | artificial mixing; bubble plumes; cyanobacteria; dams; lake restoration; Microcystis; Nieuwe Meer; removal; reservoirs; toxins | 10.2166/ws.2001.0003 | iwaponline.com |

For an overview of the variable descriptions, see the following table.

| variable_name | variable_type | description |
|:---|:---|:---|
| paperid | integer | ID number of the paper on the journal website |
| volume | integer | Volume number of the journal |
| issue | integer | Issue number of the journal; a combined issue (for example “5-6”) has its first number, and a supplement issue (for example “S1”) has no number and is missing |
| paper_url | character | Official website url of the paper |
| journal | character | Full name of the journal |
| title | character | Title of the paper |
| published_year | integer | Year of publication |
| is_supp | logical | Whether the paper has supplementary materials |
| num_supp | integer | Number of supplementary material files |
| supp_file_type | character | File types of the supplementary materials separated by a semicolon when there are multiple |
| supp_url | character | Website urls of the supplementary materials separated by a semicolon when there are multiple |
| supp_has_data_file | logical | Whether the supplementary materials include a data file, judged by file type (xlsx, xls, ods, csv, tsv, dta, sav, rds, rda, json, xml, txt, asc, dat, kml, shp, nc, zip, gz, rar, 7z): TRUE when at least one file has such a type, FALSE when the paper has supplementary materials and none has, missing when the paper has no supplementary materials. The variable does not say what a file holds |
| num_authors | integer | Number of the authors |
| first_author_name | character | Name of the first author |
| first_author_affiliation | character | Academic affiliation of the first author |
| first_author_affiliation_country | character | Country of the first author parsed from first_author_affiliation variable encoded with United Nations names |
| first_author_orcid | character | ORCID of the first author |
| correspondence_author_name | character | Name of the correspondence author |
| correspondence_author_affiliation | character | Academic affiliation of the correspondence author |
| correspondence_author_affiliation_country | character | Country of the correspondence author parsed from correspondence_author_affiliation variable encoded with United Nations names |
| correspondence_author_orcid | character | ORCID of the correspondence author |
| has_das | logical | Whether the paper has a data availability statement |
| das | character | Original data availability statement of the paper. NA if it does not have a data availability statement. |
| das_type | factor | Type of the data availability statement, one of six levels: “in paper” (data in full paper scope like supplementary material or appendix or main content), “on request” (data available on request to the authors), “available in online repository” (the authors deposited the data of the study in a data repository), “available online outside a repository” (data are online in a place that is no such deposit, which covers the authors’ own data outside a data repository, like a code hosting platform or a file sharing link, and public third party sources the authors did not deposit to, like portals of governments, agencies and survey programmes), “not shareable” (data is not shareable), “no data generated” (the study produced no datasets). NA if the paper has no data availability statement, or if its statement fits none of the six levels. |
| das_repo_url | character | Website urls of the data named in the data availability statement, whether or not the place counts as a data repository (see das_type), separated by a semicolon when there are multiple |
| keywords | character | Keywords of the paper separated by a semicolon |
| doi | character | DOI of the paper. Collected by the R scraper; populated for every row |
| url_source | character | Publisher website of the paper |

### jwh

The dataset `jwh` contains data on all articles of the [*Journal of
Water and Health*](https://iwaponline.com/jwh), collected with the same
R scraper as `washdev` and sharing its schema. It has 2013 observations
from 2003 to 2026. Like Water Supply, it does not enforce a data
availability policy.

``` r

jwh |>
  head(3) |>
  gt::gt() |>
  gt::as_raw_html()
```

| paperid | volume | issue | paper_url | journal | title | published_year | is_supp | num_supp | supp_file_type | supp_url | supp_has_data_file | num_authors | first_author_name | first_author_affiliation | first_author_affiliation_country | first_author_orcid | correspondence_author_name | correspondence_author_affiliation | correspondence_author_affiliation_country | correspondence_author_orcid | has_das | das | das_type | das_repo_url | keywords | doi | url_source |
|---:|---:|---:|:---|:---|:---|---:|:--:|---:|:---|:---|:--:|---:|:---|:---|:---|:---|:---|:---|:---|:---|:--:|:---|:--:|:---|:---|:---|:---|
| 1786 | 1 | 1 | <https://iwaponline.com/jwh/article/1/1/1/1786/Editorial> | Journal of Water and Health | Editorial | 2003 | FALSE | 0 | NA | NA | NA | 1 | Joan Jofre | Health Related Water Microbiology Specialist Group, International Water Association | NA | NA | NA | NA | NA | NA | FALSE | NA | NA | NA | NA | 10.2166/wh.2003.0001 | iwaponline.com |
| 1789 | 1 | 1 | <https://iwaponline.com/jwh/article/1/1/3/1789/The-potential-for-health-risks-from-intrusion-of> | Journal of Water and Health | The potential for health risks from intrusion of contaminants into the distribution system from pressure transients | 2003 | FALSE | 0 | NA | NA | NA | 5 | Mark W. LeChevallier | American Water, 1025 Laurel Oak Rd, PO Box 1770, Voorhees, NJ 08043, USA | United States of America | NA | Mark W. LeChevallier | American Water, 1025 Laurel Oak Rd, PO Box 1770, Voorhees, NJ 08043, USA | United States of America | NA | FALSE | NA | NA | NA | contamination; distribution system; hydraulic surge; intrusion; pressure; viruses | 10.2166/wh.2003.0002 | iwaponline.com |
| 1787 | 1 | 1 | <https://iwaponline.com/jwh/article/1/1/15/1787/A-novel-technology-to-improve-drinking-water> | Journal of Water and Health | A novel technology to improve drinking water quality: a microbiological evaluation of in-home flocculation and chlorination in rural Guatemala | 2003 | FALSE | 0 | NA | NA | NA | 5 | Josefa M. Rangel | Foodborne and Diarrheal Diseases Branch, Mailstop A38, Division of Bacterial and Mycotic Diseases, National Center for Infectious Diseases, Centers for Disease Control and Prevention, Atlanta, GA, 30333, USA | United States of America | NA | Stephen Luby | Foodborne and Diarrheal Diseases Branch, Mailstop A38, Division of Bacterial and Mycotic Diseases, National Center for Infectious Diseases, Centers for Disease Control and Prevention, Atlanta, GA, 30333, USA | United States of America | NA | FALSE | NA | NA | NA | chlorine; flocculant; Guatemala; water microbiology; water purification; water storage | 10.2166/wh.2003.0003 | iwaponline.com |

For an overview of the variable descriptions, see the following table.

| variable_name | variable_type | description |
|:---|:---|:---|
| paperid | integer | ID number of the paper on the journal website |
| volume | integer | Volume number of the journal |
| issue | integer | Issue number of the journal; a combined issue (for example “5-6”) has its first number, and a supplement issue (for example “S1”) has no number and is missing |
| paper_url | character | Official website url of the paper |
| journal | character | Full name of the journal |
| title | character | Title of the paper |
| published_year | integer | Year of publication |
| is_supp | logical | Whether the paper has supplementary materials |
| num_supp | integer | Number of supplementary material files |
| supp_file_type | character | File types of the supplementary materials separated by a semicolon when there are multiple |
| supp_url | character | Website urls of the supplementary materials separated by a semicolon when there are multiple |
| supp_has_data_file | logical | Whether the supplementary materials include a data file, judged by file type (xlsx, xls, ods, csv, tsv, dta, sav, rds, rda, json, xml, txt, asc, dat, kml, shp, nc, zip, gz, rar, 7z): TRUE when at least one file has such a type, FALSE when the paper has supplementary materials and none has, missing when the paper has no supplementary materials. The variable does not say what a file holds |
| num_authors | integer | Number of the authors |
| first_author_name | character | Name of the first author |
| first_author_affiliation | character | Academic affiliation of the first author |
| first_author_affiliation_country | character | Country of the first author parsed from first_author_affiliation variable encoded with United Nations names |
| first_author_orcid | character | ORCID of the first author |
| correspondence_author_name | character | Name of the correspondence author |
| correspondence_author_affiliation | character | Academic affiliation of the correspondence author |
| correspondence_author_affiliation_country | character | Country of the correspondence author parsed from correspondence_author_affiliation variable encoded with United Nations names |
| correspondence_author_orcid | character | ORCID of the correspondence author |
| has_das | logical | Whether the paper has a data availability statement |
| das | character | Original data availability statement of the paper. NA if it does not have a data availability statement. |
| das_type | factor | Type of the data availability statement, one of six levels: “in paper” (data in full paper scope like supplementary material or appendix or main content), “on request” (data available on request to the authors), “available in online repository” (the authors deposited the data of the study in a data repository), “available online outside a repository” (data are online in a place that is no such deposit, which covers the authors’ own data outside a data repository, like a code hosting platform or a file sharing link, and public third party sources the authors did not deposit to, like portals of governments, agencies and survey programmes), “not shareable” (data is not shareable), “no data generated” (the study produced no datasets). NA if the paper has no data availability statement, or if its statement fits none of the six levels. |
| das_repo_url | character | Website urls of the data named in the data availability statement, whether or not the place counts as a data repository (see das_type), separated by a semicolon when there are multiple |
| keywords | character | Keywords of the paper separated by a semicolon |
| doi | character | DOI of the paper. Collected by the R scraper; populated for every row |
| url_source | character | Publisher website of the paper |

### aqua

The dataset `aqua` contains data on all articles of the journal [*AQUA -
Water Infrastructure, Ecosystems and
Society*](https://iwaponline.com/aqua) in the journal’s online archive,
collected with the same R scraper as `washdev` and sharing its schema.
It has 1819 observations from 1998 to 2026, of which 539 carry a data
availability statement. The journal changed its title during this
period; the dataset uses the current title for every year.

``` r

aqua |>
  head(3) |>
  gt::gt() |>
  gt::as_raw_html()
```

| paperid | volume | issue | paper_url | journal | title | published_year | is_supp | num_supp | supp_file_type | supp_url | supp_has_data_file | num_authors | first_author_name | first_author_affiliation | first_author_affiliation_country | first_author_orcid | correspondence_author_name | correspondence_author_affiliation | correspondence_author_affiliation_country | correspondence_author_orcid | has_das | das | das_type | das_repo_url | keywords | doi | url_source |
|---:|---:|---:|:---|:---|:---|---:|:--:|---:|:---|:---|:--:|---:|:---|:---|:---|:---|:---|:---|:---|:---|:--:|:---|:--:|:---|:---|:---|:---|
| 30454 | 47 | 1 | <https://iwaponline.com/aqua/article/47/1/1/30454/Results-of-a-survey-on-asbestos-fibre> | AQUA - Water Infrastructure, Ecosystems and Society | Results of a survey on asbestos fibre contamination of drinking water in Tuscany, Italy | 1998 | FALSE | 0 | NA | NA | NA | 5 | M. Cherubini | ARPAT—Agenzia Regionale Protezione Ambientale della Toscana—Firenze | NA | NA | NA | NA | NA | NA | FALSE | NA | NA | NA | NA | 10.2166/aqua.1998.0002 | iwaponline.com |
| 30460 | 47 | 1 | <https://iwaponline.com/aqua/article/47/1/9/30460/Modeling-simulation-and-operational-parameters-of> | AQUA - Water Infrastructure, Ecosystems and Society | Modeling, simulation and operational parameters of dissolved air flotation | 1998 | FALSE | 0 | NA | NA | NA | 3 | Y. Matsui | Department of Civil Engineering, Gifu University, 1-1 Yanagido, Gifu 501-11, Japan | Japan | NA | NA | NA | NA | NA | FALSE | NA | NA | NA | NA | 10.2166/aqua.1998.0003 | iwaponline.com |
| 30455 | 47 | 1 | <https://iwaponline.com/aqua/article/47/1/21/30455/Effects-of-iron-and-manganese-on-the-scaling> | AQUA - Water Infrastructure, Ecosystems and Society | Effects of iron and manganese on the scaling potentiality of water | 1998 | FALSE | 0 | NA | NA | NA | 3 | B. Pernot | Equipe Chimie des Eaux, Laboratoire de Corrosion et Traitements de Surface (EA no. 476), Faculté des Sciences et Techniques, 25030 Besancon Cedex, France | France | NA | NA | NA | NA | NA | FALSE | NA | NA | NA | NA | 10.2166/aqua.1998.0004 | iwaponline.com |

For an overview of the variable descriptions, see the following table.

| variable_name | variable_type | description |
|:---|:---|:---|
| paperid | integer | ID number of the paper on the journal website |
| volume | integer | Volume number of the journal |
| issue | integer | Issue number of the journal; a combined issue (for example “5-6”) has its first number, and a supplement issue (for example “S1”) has no number and is missing |
| paper_url | character | Official website url of the paper |
| journal | character | Full name of the journal |
| title | character | Title of the paper |
| published_year | integer | Year of publication |
| is_supp | logical | Whether the paper has supplementary materials |
| num_supp | integer | Number of supplementary material files |
| supp_file_type | character | File types of the supplementary materials separated by a semicolon when there are multiple |
| supp_url | character | Website urls of the supplementary materials separated by a semicolon when there are multiple |
| supp_has_data_file | logical | Whether the supplementary materials include a data file, judged by file type (xlsx, xls, ods, csv, tsv, dta, sav, rds, rda, json, xml, txt, asc, dat, kml, shp, nc, zip, gz, rar, 7z): TRUE when at least one file has such a type, FALSE when the paper has supplementary materials and none has, missing when the paper has no supplementary materials. The variable does not say what a file holds |
| num_authors | integer | Number of the authors |
| first_author_name | character | Name of the first author |
| first_author_affiliation | character | Academic affiliation of the first author |
| first_author_affiliation_country | character | Country of the first author parsed from first_author_affiliation variable encoded with United Nations names |
| first_author_orcid | character | ORCID of the first author |
| correspondence_author_name | character | Name of the correspondence author |
| correspondence_author_affiliation | character | Academic affiliation of the correspondence author |
| correspondence_author_affiliation_country | character | Country of the correspondence author parsed from correspondence_author_affiliation variable encoded with United Nations names |
| correspondence_author_orcid | character | ORCID of the correspondence author |
| has_das | logical | Whether the paper has a data availability statement |
| das | character | Original data availability statement of the paper. NA if it does not have a data availability statement. |
| das_type | factor | Type of the data availability statement, one of six levels: “in paper” (data in full paper scope like supplementary material or appendix or main content), “on request” (data available on request to the authors), “available in online repository” (the authors deposited the data of the study in a data repository), “available online outside a repository” (data are online in a place that is no such deposit, which covers the authors’ own data outside a data repository, like a code hosting platform or a file sharing link, and public third party sources the authors did not deposit to, like portals of governments, agencies and survey programmes), “not shareable” (data is not shareable), “no data generated” (the study produced no datasets). NA if the paper has no data availability statement, or if its statement fits none of the six levels. |
| das_repo_url | character | Website urls of the data named in the data availability statement, whether or not the place counts as a data repository (see das_type), separated by a semicolon when there are multiple |
| keywords | character | Keywords of the paper separated by a semicolon |
| doi | character | DOI of the paper. Collected by the R scraper; populated for every row |
| url_source | character | Publisher website of the paper |

### ploswater

The dataset `ploswater` contains data on all articles of the journal
[*PLOS Water*](https://journals.plos.org/water/) from its first volume
(2022) onward, collected through the public PLOS API rather than web
scraping. It has 486 observations. Data availability statements are
mandatory at PLOS, so the interesting variation lies in `das_type`,
`das_repo_url`, and `das_repo_name`, which describe how and where the
data behind each article is stored. All article types are included; use
`article_type` to restrict to research articles.

``` r

ploswater |>
  head(3) |>
  gt::gt() |>
  gt::as_raw_html()
```

| paperid | volume | issue | paper_url | journal | title | published_year | is_supp | num_supp | supp_file_type | supp_url | supp_has_data_file | num_authors | first_author_name | first_author_affiliation | first_author_affiliation_country | first_author_orcid | correspondence_author_name | correspondence_author_affiliation | correspondence_author_affiliation_country | correspondence_author_orcid | has_das | das | das_type | das_repo_url | das_repo_name | accessible_data_url | accessible_data_in_das | code_type | code_url | code_source | keywords | url_source | doi | article_type | publication_date |
|:---|---:|---:|:---|:---|:---|---:|:--:|---:|:---|:---|:--:|---:|:---|:---|:---|:---|:---|:---|:---|:---|:--:|:---|:--:|:---|:---|:---|:--:|:--:|:---|:---|:---|:---|:---|:---|---:|
| 10.1371/journal.pwat.0000058 | 1 | 12 | <https://journals.plos.org/water/article?id=10.1371/journal.pwat.0000058> | PLOS Water | Water remains a blind spot in climate change policies | 2022 | FALSE | 0 | NA | NA | NA | 9 | Hervé Douville | Centre National de Recherches Météorologiques, Université de Toulouse, Météo-France, CNRS, Toulouse, France | France | NA | Hervé Douville | Centre National de Recherches Météorologiques, Université de Toulouse, Météo-France, CNRS, Toulouse, France | France | NA | FALSE | NA | NA | NA | NA | NA | NA | nothing stated | NA | NA | /Earth sciences/Atmospheric science/Climatology/Climate change; /Earth sciences/Atmospheric science/Climatology/Climate change/Anthropogenic climate change; /Earth sciences/Atmospheric science/Climatology/Climate change/Global warming; /Earth sciences/Atmospheric science/Climatology/Climate modeling; /Earth sciences/Atmospheric science/Meteorology/Rain; /Earth sciences/Hydrology/Water cycle; /Ecology and environmental sciences/Drought; /Ecology and environmental sciences/Natural resources/Water resources; /Research and analysis methods/Simulation and modeling/Climate modeling | journals.plos.org | 10.1371/journal.pwat.0000058 | Review | 2022-12-15 |
| 10.1371/journal.pwat.0000070 | 2 | 1 | <https://journals.plos.org/water/article?id=10.1371/journal.pwat.0000070> | PLOS Water | Understanding household self-supply use and management using a mixed-methods approach in urban Indonesia | 2023 | TRUE | 2 | docx; docx | <https://journals.plos.org/water/article/file?id=10.1371/journal.pwat.0000070.s001&type=supplementary>; <https://journals.plos.org/water/article/file?id=10.1371/journal.pwat.0000070.s002&type=supplementary> | FALSE | 7 | Franziska Genter | Institute for Sustainable Futures, University of Technology Sydney, Ultimo, NSW, Australia | Australia | <https://orcid.org/0000-0001-5867-4671> | Franziska Genter | Institute for Sustainable Futures, University of Technology Sydney, Ultimo, NSW, Australia | Australia | <https://orcid.org/0000-0001-5867-4671> | TRUE | Datasets for this research are available in this paper and its supplementary information files. | in paper | NA | NA | NA | NA | nothing stated | NA | NA | /Biology and life sciences/Neuroscience/Cognitive science/Cognition/Decision making; /Biology and life sciences/Neuroscience/Cognitive science/Cognitive psychology/Decision making; /Biology and life sciences/Neuroscience/Cognitive science/Cognitive psychology/Perception/Sensory perception/Taste; /Biology and life sciences/Neuroscience/Sensory perception/Taste; /Biology and life sciences/Psychology/Cognitive psychology/Decision making; /Biology and life sciences/Psychology/Cognitive psychology/Perception/Sensory perception/Taste; /Ecology and environmental sciences/Natural resources/Water resources; /Ecology and environmental sciences/Pollution/Water pollution; /Ecology and environmental sciences/Water quality; /Engineering and technology/Environmental engineering/Water management; /Physical sciences/Chemistry/Chemical elements/Chlorine; /Physical sciences/Physics/Condensed matter physics/Phase transitions/Vaporization/Boiling; /Social sciences/Psychology/Cognitive psychology/Decision making; /Social sciences/Psychology/Cognitive psychology/Perception/Sensory perception/Taste | journals.plos.org | 10.1371/journal.pwat.0000070 | Research Article | 2023-01-24 |
| 10.1371/journal.pwat.0000085 | 2 | 1 | <https://journals.plos.org/water/article?id=10.1371/journal.pwat.0000085> | PLOS Water | Issues that should be addressed at the UN 2023 Water Conference | 2023 | FALSE | 0 | NA | NA | NA | 1 | Jon Lane | World Water Week, Stockholm International Water Institute, WINZ–The Water Initiative for Net Zero, Stockholm, Sweden | Sweden | NA | Jon Lane | World Water Week, Stockholm International Water Institute, WINZ–The Water Initiative for Net Zero, Stockholm, Sweden | Sweden | NA | FALSE | NA | NA | NA | NA | NA | NA | nothing stated | NA | NA | /Earth sciences/Atmospheric science/Atmospheric chemistry/Greenhouse gases; /Earth sciences/Atmospheric science/Climatology/Climate change/Anthropogenic climate change; /Earth sciences/Geomorphology/Topography/Landforms/Wetlands; /Earth sciences/Hydrology/Surface water; /Earth sciences/Marine and aquatic sciences/Aquatic environments/Freshwater environments/Wetlands; /Ecology and environmental sciences/Aquatic environments/Freshwater environments/Wetlands; /Ecology and environmental sciences/Environmental chemistry/Atmospheric chemistry/Greenhouse gases; /Ecology and environmental sciences/Natural resources/Water resources; /Medicine and health sciences/Health care/Environmental health/Sanitation; /Medicine and health sciences/Public and occupational health/Environmental health/Sanitation; /Physical sciences/Chemistry/Chemical compounds/Methane; /Physical sciences/Chemistry/Environmental chemistry/Atmospheric chemistry/Greenhouse gases; /Social sciences/Political science/Governments | journals.plos.org | 10.1371/journal.pwat.0000085 | Opinion | 2023-01-24 |

For an overview of the variable descriptions, see the following table.

| variable_name | variable_type | description |
|:---|:---|:---|
| paperid | character | DOI of the paper; identical to the doi variable |
| volume | integer | Volume number of the journal; volume 1 is 2022 |
| issue | integer | Issue number of the journal |
| paper_url | character | Official website url of the paper |
| journal | character | Full name of the journal |
| title | character | Title of the paper |
| published_year | integer | Year of publication |
| is_supp | logical | Whether the paper has supplementary materials |
| num_supp | integer | Number of supplementary material files |
| supp_file_type | character | File types of the supplementary materials separated by a semicolon when there are multiple |
| supp_url | character | Website urls of the supplementary materials separated by a semicolon when there are multiple. Stable download endpoints that do not expire |
| supp_has_data_file | logical | Whether the supplementary materials include a data file, judged by file type (xlsx, xls, ods, csv, tsv, dta, sav, rds, rda, json, xml, txt, asc, dat, kml, shp, nc, zip, gz, rar, 7z): TRUE when at least one file has such a type, FALSE when the paper has supplementary materials and none has, missing when the paper has no supplementary materials. The variable does not say what a file holds |
| num_authors | integer | Number of the authors |
| first_author_name | character | Name of the first author |
| first_author_affiliation | character | Academic affiliation of the first author |
| first_author_affiliation_country | character | Country of the first author parsed from first_author_affiliation encoded with United Nations names |
| first_author_orcid | character | ORCID of the first author |
| correspondence_author_name | character | Name of the correspondence author |
| correspondence_author_affiliation | character | Academic affiliation of the correspondence author |
| correspondence_author_affiliation_country | character | Country of the correspondence author parsed from correspondence_author_affiliation encoded with United Nations names |
| correspondence_author_orcid | character | ORCID of the correspondence author |
| has_das | logical | Whether the paper has a data availability statement |
| das | character | Original data availability statement of the paper. NA if it does not have a data availability statement |
| das_type | factor | Type of the data availability statement, one of six levels: “in paper” (data in full paper scope like supplementary material or appendix or main content), “on request” (data available on request to the authors), “available in online repository” (the authors deposited the data of the study in a data repository), “available online outside a repository” (data are online in a place that is no such deposit, which covers the authors’ own data outside a data repository, like a code hosting platform or a file sharing link, and public third party sources the authors did not deposit to, like portals of governments, agencies and survey programmes), “not shareable” (data is not shareable), “no data generated” (the study produced no datasets). NA if the paper has no data availability statement, or if its statement fits none of the six levels. |
| das_repo_url | character | Website urls and dataset DOIs mentioned in the data availability statement, whether or not the place counts as a data repository (see das_type), separated by a semicolon when there are multiple |
| das_repo_name | character | Platforms recognized behind das_repo_url (e.g. zenodo dryad figshare osf github dataverse), whether or not the platform counts as a data repository (see das_type), separated by a semicolon when there are multiple |
| accessible_data_url | character | Link behind the button “Accessible Data” on the article page of the journal, read from the page on the date in data-raw/ploswater-accessible-data.csv. Missing when the article page has no button. The button marks a link to a place online; it does not say that the data of the study are there |
| accessible_data_in_das | logical | Whether accessible_data_url appears in the data availability statement (das). A link with a DOI is compared as a DOI and a link to an NCBI BioProject by its accession. Missing when the article page has no button |
| code_type | factor | Whether and where the article shares analysis code, read from the data availability statement and the full text: in repository with DOI, on hosting platform, in supplement, on request, nothing stated. Where an article names several places, the most open one decides. “nothing stated” means that the article names no shared code; it does not say that no code exists |
| code_url | character | Link in the sentence that sets code_type. Missing when the sentence gives no link and when code_type is “nothing stated” |
| code_source | character | Where the article names the shared code: statement (the data availability statement), text (the full text or the supplementary files), or both. Missing when code_type is “nothing stated” |
| keywords | character | Subject terms of the paper from the PLOS search API separated by a semicolon. PLOS Water articles carry no author keywords in their XML |
| url_source | character | Publisher website of the paper |
| doi | character | DOI of the paper |
| article_type | character | Article type e.g. Research Article or Opinion or Review |
| publication_date | date | Date of publication (ISO 8601) |

## Example

### washdev

1.  What are the top 10 countries(or regions) the first authors from in
    the *Journal of Water, Sanitation and Hygiene for Development*?

``` r

library(washopenresearch)

washdev |> 
  filter(!is.na(first_author_affiliation_country)) |>
  group_by(first_author_affiliation_country) |>
  summarise(count=n()) |>
  arrange(desc(count)) |>
  head(10) |>
  ggplot() +
    geom_col(aes(x = reorder(first_author_affiliation_country, count), 
                 y = count)) +
    labs(title = "Top 10 countries of first author",
        subtitle = "in the Journal of Water, Sanitation and Hygiene for Development",
        x = "Country of the first author", y = "Number of articles") +
    scale_x_discrete(labels = scales::label_wrap(15))+
    coord_flip() +
    theme_classic()
```

![](reference/figures/README-washdev_first_author_countries-1.png)

2.  What are the top choices of keywords in WASHDEV?

Each publication may provide a list of keywords, typically 5-7, to
summarize the topics of the article. Here we compile all keywords and
calculate their frequency to be used.

``` r

keywords_freq <- washdev$keywords |>
    str_split("; ") |>
    unlist() |>
    str_to_lower() |>
  table() |>
  as.data.frame() |>
  as_tibble() |>
  arrange(desc(Freq))

# Top 20 keywords
ggplot(data = head(keywords_freq, 20)) +
  geom_bar(aes(x = reorder(Var1, Freq), y=Freq), stat = "identity") +
  coord_flip() +
  labs(
    title = "Top 20 keywords",
    subtitle = "in the Journal of Water, Sanitation and Hygiene for Development",
    x = "Keyword", y = "Number of articles"
  ) +
  theme_bw()
```

![](reference/figures/README-washdev_keyword_frequency-1.png)

## Method

We describe the raw data collection procedure of each dataset in this
section. The collection is scripted in R; the scripts live in
`data-raw/` and the run order is documented in `data-raw/README.md`.

### washdev, ws, jwh and aqua

All four IWA journals are collected by the same R scraper. First, each
publication link is scraped by iterating the table of contents of all
volumes. This step delivers a table containing the paper ID, volume
number, issue number, publication url, journal title, publication title,
and published year. Then, for each publication, the remaining variables
are retrieved from the article’s html using that url, rule-based, to
find the relevant fields (for example supplementary materials) and
extract the value.

All four journals are scraped with `data-raw/iwa_scraping.R`. Because
they share one schema, the cleaning that follows is shared too:
`process_iwa_journal()` in `data-raw/helpers.R` handles encoding repair,
column harmonisation, country standardisation and the multi-value
fields, while the data availability statement mapping and the review
files stay per-journal.

A statement that no rule maps has no `das_type` and is listed in a
review file per journal (`data-raw/*-das-review.csv`) until a row in the
journal’s decision sheet (`data-raw/*-das-fixes.csv`) settles it, so
nothing is silently reclassified. The same applies to affiliations whose
country could not be standardised (`data-raw/*-country-review.csv`).

`das_type` has the same six levels in every dataset: “in paper”, “on
request”, “available in online repository”, “available online outside a
repository”, “not shareable” and “no data generated”. “available in
online repository” means that the authors deposited the data of the
study in a data repository. `data-raw/data-repositories.csv` lists the
hosts that count. “available online outside a repository” covers the
authors’ own data outside a data repository (GitHub or a similar
platform alone, a file sharing link) and public third party sources the
authors did not deposit to (portals of governments, agencies and survey
programmes).

“in paper” covers data in the manuscript and data in the supplementary
materials. `supp_has_data_file` tells the two apart as far as file types
can: it is `TRUE` when the supplementary materials include a data file
such as a spreadsheet, a CSV file or an archive, and `FALSE` when they
hold documents or images only. It does not say what a file holds.

`ploswater` has two variables on what the journal shows. Some article
pages of PLOS Water carry a button “Accessible Data”;
`accessible_data_url` is the link behind it and `accessible_data_in_das`
says whether the statement names that link. The button marks a link to a
place online, a code repository included. It does not say that the data
of the study are there.

`ploswater` also says whether an article shares analysis code.
`code_type` is the place (“in repository with DOI”, “on hosting
platform”, “in supplement”, “on request” or “nothing stated”),
`code_url` the link and `code_source` whether the article names the code
in its statement, in its text or in both. “nothing stated” means that
the article names no shared code. It does not say that no code exists.

## Data acquisition, legal basis and ethics

**What is collected, from where.** For each article: bibliographic
metadata, the data availability statement, the supplementary material
facts, author names, affiliations and ORCID iDs, and keywords. PLOS
Water comes from the PLOS search API and the article XML. The four IWA
journals come from paced crawling of open access article pages on
iwaponline.com, which offers no API; IWA’s rights page states that its
open access licences allow crawling.

**What is not collected.** Author email addresses left the datasets in
0.4.0 and the raw snapshots in 0.5.0, and the git history was rewritten
on 5 October 2026 to remove them from every earlier commit (#94). Ten
addresses that authors wrote inside a data availability statement remain
in review tables of earlier commits. Phone and fax numbers printed after
an affiliation or inside a statement left the datasets and the raw
snapshots in 1.0.0 (#108); earlier commits and the releases up to 0.6.0
still carry them. Access tokens, passwords and signed links inside
statements are removed before storage.

**Legal basis.** Reproduction for scientific research under Article 24d
of the Swiss Copyright Act (the package is maintained in Switzerland)
and, in the publishers’ jurisdictions, text and data mining for research
under Articles 3 and 4 of EU Directive 2019/790 and section 29A of the
UK Copyright, Designs and Patents Act. The data are bibliographic facts
under CC BY 4.0.

**How the clients behave.** Every client identifies the project, version
and contact address, checks each host’s robots.txt before a run, honours
its crawl delay and paces its requests. No client presents a false user
agent; a site that refuses the identified client stops the run. Details
in `data-raw/README.md`.

**Personal data kept, and corrections.** Names, affiliations and ORCID
iDs stay because the research questions use author country and
attribution. To correct or remove an entry, write to the maintainer
named in `DESCRIPTION` or open an issue; the change lands in the next
release.

## License

Data are available as
[CC-BY](https://github.com/openwashdata/washopenresearch/blob/main/LICENSE.md).

## Citation

Published by openwashdata, <https://openwashdata.org>.

Please cite this package using:

``` r

citation("washopenresearch")
#> To cite package 'washopenresearch' in publications use:
#> 
#>   Schöbitz L, Zhong M, Luz L, Dubey Y, Tilley E (2026).
#>   "washopenresearch: Data and code sharing practices in WASH research
#>   journals." doi:10.5281/zenodo.11185699
#>   <https://doi.org/10.5281/zenodo.11185699>.
#>   <https://openwashdata.github.io/washopenresearch/>.
#> 
#> A BibTeX entry for LaTeX users is
#> 
#>   @Misc{schobitz_etall:2026,
#>     title = {washopenresearch: Data and code sharing practices in WASH research journals},
#>     author = {Lars Schöbitz and Mian Zhong and Ludwig Luz and Yash Dubey and Elizabeth Tilley},
#>     year = {2026},
#>     doi = {10.5281/zenodo.11185699},
#>     url = {https://openwashdata.github.io/washopenresearch/},
#>     abstract = {An R data package about data sharing in water, sanitation and hygiene (WASH) research. For each published article, it records whether and how the authors made their data available. The package holds five datasets, `washdev`, `ws`, `jwh`, `aqua` and `ploswater`, with articles published since 1998. Each dataset covers every article of one journal: four journals of IWA Publishing and PLOS Water. For each article the data record bibliographic metadata, the data availability statement and its type, the supplementary files, author names, affiliations, countries and ORCID iDs, and keywords. For PLOS Water, the data also record whether and where the authors shared their code. The four IWA journals are a snapshot of October 2026. PLOS Water is collected through its public API and updated monthly. A pipeline rebuilds every dataset from saved copies of the source pages and from tables that record each manual correction, and checks it against written validation rules. The datasets are released under CC BY 4.0 as CSV, Excel and R data files with a data dictionary.},
#>     keywords = {data availability statements,data sharing,open research data,FAIR data,water sanitation and hygiene,metascience,research data management,R package,reproducible pipeline,open data,washdata,open-data,open-research-data,open-science,openwashdata,sanitation,wash},
#>     version = {1.0.0},
#>   }
```
