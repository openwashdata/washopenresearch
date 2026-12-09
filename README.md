

<!-- README.md is generated from README.qmd and the files in man/fragments/.
     Edit those and run: Rscript data-raw/build_pages.R -->

# washopenresearch <a href="https://openwashdata.org"><img src="man/figures/logo.png" align="right" width="120" alt="openwashdata" /></a>

<!-- badges: start -->

[![License: CC BY
4.0](https://img.shields.io/badge/License-CC_BY_4.0-lightgrey.svg)](https://creativecommons.org/licenses/by/4.0/)
[![R-CMD-check](https://github.com/openwashdata/washopenresearch/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/openwashdata/washopenresearch/actions/workflows/R-CMD-check.yaml)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.11185699.svg)](https://zenodo.org/doi/10.5281/zenodo.11185699)

<!-- badges: end -->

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

<picture>
<source media="(prefers-color-scheme: dark)" srcset="man/figures/README-das-dark.png">
<img src="man/figures/README-das-light.png" width="100%" alt="Horizontal stacked bar chart, one bar per journal, of the types of data availability statement in articles published since 2021. In PLOS Water 38 percent of the statements name data in an online repository; in the four IWA journals it is 1 to 4 percent, and two thirds or more say that the data are in the paper.">
</picture>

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

The package site has an interactive version of this chart, the variables
of every dataset with an example value, and the method:
<https://openwashdata.github.io/washopenresearch/>.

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
articles about (1) article metadata (e.g. title, first author,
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

``` text
Schöbitz L, Zhong M, Luz L, Dubey Y, Tilley E (2026). washopenresearch: Data and code sharing practices in WASH research journals. Version 1.0.0. Zenodo. https://doi.org/10.5281/zenodo.11185699. https://openwashdata.github.io/washopenresearch/
```

The same reference as a file for a reference manager:
[BibTeX](https://openwashdata.github.io/washopenresearch/washopenresearch.bib).
On GitHub, “Cite this repository” in the sidebar gives it in APA style.
The DOI above always leads to the newest version; the DOI of one version
is on its page on Zenodo.
