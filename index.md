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
the four IWA journals it is 1 to 4 percent, and two thirds or more say
that the data are in the paper.](reference/figures/README-das-light.png)

Point at a bar to see the number of articles behind it.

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

### ws

The dataset `ws` contains data on all articles of the journal [*Water
Supply*](https://iwaponline.com/ws), collected with the same R scraper
as `washdev` and sharing its schema. It has 4884 observations from 2001
to 2026, the longest run in the package. Water Supply does not enforce a
data availability policy, so most articles carry no statement at all;
where one exists, `das_type` records what it claims.

### jwh

The dataset `jwh` contains data on all articles of the [*Journal of
Water and Health*](https://iwaponline.com/jwh), collected with the same
R scraper as `washdev` and sharing its schema. It has 2013 observations
from 2003 to 2026. Like Water Supply, it does not enforce a data
availability policy.

### aqua

The dataset `aqua` contains data on all articles of the journal [*AQUA -
Water Infrastructure, Ecosystems and
Society*](https://iwaponline.com/aqua) in the journal’s online archive,
collected with the same R scraper as `washdev` and sharing its schema.
It has 1819 observations from 1998 to 2026, of which 539 carry a data
availability statement. The journal changed its title during this
period; the dataset uses the current title for every year.

### ploswater

The dataset `ploswater` contains data on all articles of the journal
[*PLOS Water*](https://journals.plos.org/water/) from its first volume
(2022) onward, collected through the public PLOS API rather than web
scraping. It has 486 observations. Data availability statements are
mandatory at PLOS, so the interesting variation lies in `das_type`,
`das_repo_url`, and `das_repo_name`, which describe how and where the
data behind each article is stored. All article types are included; use
`article_type` to restrict to research articles.

### Variables

The four datasets of the IWA journals, `washdev`, `ws`, `jwh` and
`aqua`, have the same 28 variables. The example is the first value in
`washdev`.

[TABLE]

`ploswater` has these 28 variables too, with the DOI of the article as
`paperid`, and 8 more.

[TABLE]

The help page of each dataset lists its variables as well:
[reference](https://openwashdata.github.io/washopenresearch/reference/).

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

![](reference/figures/home-washdev_first_author_countries-1.png)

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

![](reference/figures/home-washdev_keyword_frequency-1.png)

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

``` markdown
Schöbitz L, Zhong M, Luz L, Dubey Y, Tilley E (2026). washopenresearch: Data and code sharing practices in WASH research journals. Version 1.0.0. Zenodo. https://doi.org/10.5281/zenodo.11185699. https://openwashdata.github.io/washopenresearch/
```

The same reference as a file for a reference manager:
[BibTeX](https://openwashdata.github.io/washopenresearch/washopenresearch.bib).
On GitHub, “Cite this repository” in the sidebar gives it in APA style.
The DOI above always leads to the newest version; the DOI of one version
is on its page on Zenodo.
