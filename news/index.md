# Changelog

## washopenresearch (development version)

- `.zenodo.json` names the language of the dataset (English), so the
  Zenodo record of each release carries it. The funding has no grant
  number and cannot be written in `.zenodo.json`; it is set on the
  Zenodo record after each release
  ([\#101](https://github.com/openwashdata/washopenresearch/issues/101)).

## washopenresearch 1.0.0

Version 1.0.0 holds five datasets, each a whole journal: `washdev`,
`ws`, `jwh`, `aqua` and `ploswater`. The two small datasets
`uncnewsletter` and `datapapers` were removed, and version 0.6.0 is the
last version that holds them. `das_type` has one set of six levels in
every dataset, and “available in online repository” now means a deposit
by the authors in a data repository. The monthly update of December 2026
adds 5 articles to `ploswater`. Access to the four IWA journals
(`washdev`, `ws`, `jwh`, `aqua`) is still open. iwaponline.com refuses
the client of this project since it identifies itself, the project does
not fetch with a false user agent, and a request to IWA Publishing for
access is in preparation. Until access is settled, these four datasets
hold the journal issues of version 0.5.0, and Water Supply volume 3,
issue 4 stays missing from `ws`.

### Coverage

| Dataset | Updates | Articles | Years | Latest issue |
|----|----|---:|----|----|
| `washdev` | on hold | 1,173 | 2011 to 2026 | Vol. 16 Issue 6 |
| `ws` | on hold | 4,884 | 2001 to 2026 | Vol. 26 Issue 6 |
| `jwh` | on hold | 2,013 | 2003 to 2026 | Vol. 24 Issue 6 |
| `aqua` | on hold | 1,819 | 1998 to 2026 | Vol. 75 Issue 6 |
| `ploswater` | monthly | 486 | 2022 to 2026 | Vol. 5 Issue 12, published up to 2026-12-02 |

What the update command added, from `data-raw/update-log.csv`:

| Date       | Journal     | Issues added | Articles added | Finished |
|------------|-------------|-------------:|---------------:|----------|
| 2026-12-03 | `ploswater` |            1 |              5 | yes      |

### Breaking changes

- The datasets `uncnewsletter` (173 articles) and `datapapers` (8
  articles) were removed from the package. Version 0.6.0 is the last
  version that holds them:
  <https://github.com/openwashdata/washopenresearch/releases/tag/v0.6.0>.
  That release keeps both datasets, their CSV and XLSX exports, their
  raw inputs and the code that built them. The package now holds the
  five whole journal datasets `washdev`, `ws`, `jwh`, `aqua` and
  `ploswater`. These five did not change with the removal.

- Removed with the two datasets: their help pages, their rows in the
  data dictionary, their sections and examples in the README, their raw
  inputs, sheets and scripts in `data-raw/`, and the rule of the
  validation gate that fixed their row counts.

- `das_type` has the same six levels in every dataset, in the same
  order: “in paper”, “on request”, “available in online repository”,
  “available online outside a repository”, “not shareable” and “no data
  generated”. Up to version 0.6.0 the four IWA datasets declared only
  the levels that occurred, and a statement that no rule mapped kept its
  full text as a level of its own (`levels(ws$das_type)` had 30 values).
  A statement that fits none of the six levels now has a missing
  `das_type`, and its text is in `das`. No row count and no other column
  changed.

- `issue` is an integer in every dataset. In `ws`, `jwh` and `aqua` it
  was text up to version 0.6.0. A combined issue now has its first
  number (“1-2” is 1, “5-6” is 5; 352 articles in `ws`, 53 in `aqua`). A
  supplement issue (“S1”, “S2”; 49 articles in `jwh`, volumes 4 to 7)
  has no number and is missing, because 1 would place it in the regular
  issue 1 of the same volume. The label of the journal site stays in
  `paper_url` and in the raw snapshots. The four IWA datasets now have
  the same type in every column and can be stacked with
  [`dplyr::bind_rows()`](https://dplyr.tidyverse.org/reference/bind_rows.html).

- “available in online repository” has a strict meaning from this
  version on: the authors deposited the data of the study in a data
  repository (for example Zenodo, figshare, Dryad, OSF, a Dataverse,
  HydroShare, a sequence archive or an institutional data repository).
  The hosts, DOI prefixes and repository names that count are listed in
  `data-raw/data-repositories.csv`. A registration at
  <https://www.re3data.org> is evidence for a row of that list and is
  not the rule, because re3data also lists GitHub and portals of
  agencies.

- The new level “available online outside a repository” takes two kinds
  of statements: the authors’ own data outside a data repository (GitHub
  or a similar platform alone, a file sharing link), and public third
  party sources the authors did not deposit to (portals of governments,
  agencies and survey programmes). Up to version 0.6.0 such statements
  had “available in online repository”.

- A statement that consists of the standard sentence of IWA Publishing
  “All relevant data are available from an online repository or
  repositories” and names no place keeps “available in online
  repository” (26 statements). `das_type` records what the statement
  says.

- Of the 390 statements that had “available in online repository”, 216
  keep it and 174 move:

  | Dataset | Keep the level | To “available online outside a repository” | To “in paper” | To “on request” | To “not shareable” | To “no data generated” | To no level |
  |----|---:|---:|---:|---:|---:|---:|---:|
  | `washdev` | 19 | 24 | 0 | 0 | 0 | 0 | 1 |
  | `ws` | 25 | 43 | 0 | 0 | 0 | 1 | 2 |
  | `jwh` | 26 | 21 | 0 | 0 | 1 | 0 | 2 |
  | `aqua` | 7 | 11 | 0 | 0 | 0 | 0 | 1 |
  | `ploswater` | 139 | 48 | 6 | 5 | 4 | 1 | 3 |
  | Total | 216 | 147 | 6 | 5 | 5 | 2 | 9 |

  In `ploswater` a statement with a link no longer gets the repository
  level for the link alone. Four statements moved the other way, to
  “available in online repository”. Three had “in paper”: one in `jwh`
  (the standard sentence on data in the paper, followed by a deposit
  under a DOI), one in `aqua` (the same sentence, followed by sequence
  files in the European Nucleotide Archive) and one in `ploswater` (a
  submission to GenBank). One in `ws` had “on request” and names runoff
  data on Zenodo.

- A statement that places data of the study in more than one place has
  the level of the most open place, in this order: “available in online
  repository”, “available online outside a repository”, “in paper”, “on
  request”, “not shareable”. A place counts when the statement says that
  data of the study are there. Code, model files, presentations, the
  contact page of a review board and a form for access do not count. The
  rules cannot tell a link to data from a link to code, so these
  statements are decided in the decision sheets, each with its reason.
  The maintainer set the rule on 7 December 2026, and 15 statements
  changed their level for it: 12 to “available online outside a
  repository”, 2 to “available in online repository” and 1 to “in
  paper”.

- The standard sentence of IWA Publishing “Data cannot be made publicly
  available; readers should contact the corresponding author for
  details.” is now “not shareable”. It was “on request” up to version
  0.6.0. The sentence says the data cannot be shared and offers none.
  600 statements change: 122 in `washdev`, 288 in `ws`, 99 in `jwh` and
  91 in `aqua`. A statement that adds an offer of data to the sentence
  stays “on request”.

- `das_type` before and after these three changes, for the articles with
  a statement. “Before” is the dataset with every statement decided and
  the meanings of version 0.6.0:

  | Dataset |  | in paper | on request | available in online repository | available online outside a repository | not shareable | no data generated | No level fits |
  |----|----|---:|---:|---:|---:|---:|---:|---:|
  | `washdev` | before | 372 | 128 | 44 | 0 | 0 | 0 | 1 |
  | `washdev` | after | 372 | 6 | 19 | 24 | 122 | 0 | 2 |
  | `ws` | before | 1,239 | 311 | 71 | 0 | 0 | 1 | 1 |
  | `ws` | after | 1,238 | 21 | 26 | 45 | 288 | 2 | 3 |
  | `jwh` | before | 581 | 101 | 50 | 0 | 0 | 1 | 0 |
  | `jwh` | after | 580 | 2 | 27 | 21 | 100 | 1 | 2 |
  | `aqua` | before | 422 | 98 | 19 | 0 | 0 | 0 | 0 |
  | `aqua` | after | 421 | 7 | 8 | 11 | 91 | 0 | 1 |
  | `ploswater` | before | 143 | 4 | 206 | 0 | 11 | 4 | 3 |
  | `ploswater` | after | 148 | 9 | 140 | 48 | 15 | 5 | 6 |

### New data

- `ploswater`: the monthly update of December 2026 adds 5 articles, 481
  become 486. They were published between 11 November and 2 December
  2026 in volume 5, issues 11 and 12 (4 research articles and 1
  opinion). The update changed none of the 481 articles of version
  0.6.0.
- The four IWA journals (`washdev`, `ws`, `jwh`, `aqua`) were not
  updated. They stay on hold, and their datasets hold the same articles
  as in version 0.6.0.

### New variable

- `supp_has_data_file` (logical, in all five datasets, after `supp_url`)
  says whether the supplementary materials of an article include a data
  file. It is `TRUE` when at least one file type in `supp_file_type` is
  a table (xlsx, xls, ods, csv, tsv), a format of statistics software
  (dta, sav, rds, rda), structured text (json, xml, txt, asc, dat),
  geodata (kml, shp, nc) or an archive (zip, gz, rar, 7z). It is `FALSE`
  when the article has supplementary materials and none has such a type,
  and missing when the article has no supplementary materials. The list
  is stated once, in `supp_data_file_types()` in
  `data-raw/pipeline/shared.R`.

- The variable separates two cases that share the level “in paper”: a
  statement backed by a data file in the supplement, and a statement
  that rests on the manuscript or on documents alone. `das_type` still
  says what the authors state. The variable reads file types only and
  does not say what a file holds.

  | Dataset | “in paper” | Supplement with a data file | Supplement without | No supplement |
  |----|---:|---:|---:|---:|
  | `washdev` | 372 | 22 | 136 | 214 |
  | `ws` | 1,238 | 8 | 230 | 1,000 |
  | `jwh` | 580 | 25 | 234 | 321 |
  | `aqua` | 421 | 8 | 86 | 327 |
  | `ploswater` | 148 | 71 | 63 | 14 |

- [`das_in_paper_support()`](https://openwashdata.github.io/washopenresearch/reference/das_in_paper_support.md)
  is unchanged. Its class “structured supplement” holds documents (docx,
  doc) and tables alike; `supp_has_data_file` is the variable to tell
  them apart.

- `accessible_data_url` and `accessible_data_in_das` (in `ploswater`,
  after `das_repo_name`) hold what the journal shows beside what the
  authors state
  ([\#99](https://github.com/openwashdata/washopenresearch/issues/99)).
  Some article pages of PLOS Water carry a button “Accessible Data”.
  `accessible_data_url` is the link behind it, read from the article
  page of all 486 articles on 7 December 2026, and missing when the page
  has no button. `accessible_data_in_das` says whether that link appears
  in the data availability statement; a link with a DOI is compared as a
  DOI and a link to an NCBI BioProject by its accession.

  83 of the 371 research articles have the button and no article of
  another type has it. Every one of the 83 links is named in the
  statement. The links lead to DOIs (28), GitHub (26), OSF (14), NCBI
  BioProject (10), Dryad (4) and figshare (1). The button marks a link
  to a place online. It does not say that the data of the study are
  there: 27 of the 83 articles have a `das_type` other than “available
  in online repository”.

  `data-raw/ploswater_accessible_data.R` reads the pages, one every 30
  seconds as the robots file of the journal sets, into
  `data-raw/ploswater-accessible-data.csv`. The build stops while an
  article has no row there, so a missing link means “no button” and
  never “not read”.

- `code_type`, `code_url` and `code_source` (in `ploswater`, after
  `accessible_data_in_das`) say whether an article shares analysis code,
  and where
  ([\#103](https://github.com/openwashdata/washopenresearch/issues/103)).
  `code_type` has five levels: “in repository with DOI”, “on hosting
  platform”, “in supplement”, “on request” and “nothing stated”. Where
  an article names several places, the most open one decides, as for
  `das_type`. `code_url` is the link in the sentence that sets the
  level. `code_source` says where the article names the code: in the
  data availability statement, in the text, or in both.

  The values come from the full text. `data-raw/ploswater_fulltext.R`
  reads the kept article XML and proposes level, link and source by
  rule, from sentences that name code together with a place, and from
  supplementary files that are code. `data-raw/ploswater-code-fixes.csv`
  is the decision sheet; a decision replaces the proposal and carries a
  reason. “nothing stated” means that the article names no shared code.
  It does not say that no code exists. The variables are in `ploswater`
  only, because only there the full text can be read. `ploswater` now
  has 36 variables.

  66 of the 486 articles name shared code: 33 in a repository with a
  DOI, 25 on a hosting platform and 8 in the supplement; none offers
  code on request. 65 of them are research articles (65 of 371). 38
  articles name the code in the statement only, 13 in statement and
  text, and 15 in the text only. The maintainer reviewed the 20
  proposals that rested on the text alone on 8 December 2026 and set six
  of them to “nothing stated”. The 51 proposals that rest on the
  statement stand as the rules set them.

  What the rules miss was checked on a random sample of 30 research
  articles with “nothing stated”: every sentence that mentions code,
  scripts, software or reproducibility was read. 28 name no shared code.
  One names code in a data release that it cites without a link in the
  sentence, and is now “in repository with DOI” by decision. One says
  that its code is in a GitHub repository and gives no address, and
  stays “nothing stated”. The check went by words; an article that
  shares code without any of these words would escape it.

### Changes

- The description of the package follows the data paper that describes
  version 1.0.0
  ([\#101](https://github.com/openwashdata/washopenresearch/issues/101)).
  The keywords are those of the paper, and every author carries the
  affiliation Global Health Engineering, ETH Zürich. `DESCRIPTION`,
  `CITATION.cff`, `inst/CITATION`, `.zenodo.json`, the README and the
  metadata of the package site say the same.

- Metadata review
  ([\#105](https://github.com/openwashdata/washopenresearch/issues/105)):
  the title of the package is now “Data and code sharing practices in
  WASH research journals”. It names what the five datasets hold, journal
  articles and, for `ploswater`, shared code. The description says that
  the PLOS Water data also record whether and where the authors shared
  their code. The package metadata gain a spatial coverage (Global) and
  a temporal coverage (1998 to 2 December 2026), which the package site
  and the openwashdata data catalogue read.

- Documentation review
  ([\#110](https://github.com/openwashdata/washopenresearch/issues/110)):
  the help page of each dataset now has an example, names its source and
  states its number of rows and columns, which follow the data at every
  release. The package site lists the five datasets and the two
  functions in a reference index. The README says that phone and fax
  numbers left the datasets, that the git history was rewritten on 5
  October 2026 and that `ploswater` records shared code.

- Tests review
  ([\#112](https://github.com/openwashdata/washopenresearch/issues/112)):
  the package check now runs on GitHub for every change to the `dev`
  branch, and a test confirms that no dataset holds a phone or fax
  number. The README opens with a chart: where the data are, by the data
  availability statement, for the articles of each journal published
  since 2021.

- The README is short, and the home of the package site is a page of its
  own
  ([\#118](https://github.com/openwashdata/washopenresearch/issues/118)).
  Both show the chart in a narrower shape that reads on a phone, in a
  light and a dark version. On the site the chart is interactive:
  pointing at a bar gives the number of articles. The site lists the
  variables once per schema with an example value, in place of a data
  preview and a table per dataset. The reference to cite is one line to
  copy, and
  <https://openwashdata.github.io/washopenresearch/washopenresearch.bib>
  holds it as a BibTeX file. On a phone the logo, the headings and the
  tables of the site fit the page.

- The article “Missed Opportunity” covers all five journals up to 2026
  with the statement types of this version, and its search for thirteen
  WASH data platforms was run again on the statements of this version
  (`data-raw/platforms/platform_mentions.csv`). The article on authors
  is now titled “Case study: authors in WASHDEV” and holds the keyword
  plot. The home of the site links to both articles in place of the two
  example plots, so the chart at the top is its only figure.

- After the review: the word cloud left the README, the plots of the
  README and of the article on authors have clearer labels, and the
  citation metadata name the package site
  <https://openwashdata.github.io/washopenresearch/> as the address of
  the package.

- `das_type`: every statement that no rule maps is now decided row by
  row in a decision sheet per dataset,
  `data-raw/<dataset>-das-fixes.csv` (`paperid` or `doi`, `das_type`,
  `reason`). The sheets of `washdev`, `ws`, `jwh` and `aqua` are new,
  and the sheet of `ploswater` gains 15 rows. 78 values of `das_type`
  changed:

  | Dataset | Values changed | Statement text to a level | Statement text to missing | Missing to a level |
  |----|---:|---:|---:|---:|
  | `washdev` | 14 | 6 | 1 | 7 |
  | `ws` | 27 | 26 | 1 | 0 |
  | `jwh` | 16 | 16 | 0 | 0 |
  | `aqua` | 10 | 10 | 0 | 0 |
  | `ploswater` | 11 | 0 | 0 | 11 |

  These 78 values are the step from statement texts to levels. The
  tables under “Breaking changes” show `das_type` after it (“before”)
  and after the change of the levels (“after”).

- The decision sheets accept the reserved value `none`. It sets the
  `das_type` of an article to missing where a rule gives a level and the
  statement fits none, for example a statement whose only link leads to
  an earlier publication (10 rows). An empty cell keeps the built value,
  as before. 14 statements have no level, each decided so in a sheet.

- Every row of the decision sheets and every verdict of
  `data-raw/data-repositories.csv` that the build of 6 December set
  without confirmation was read and decided by the maintainer on 7
  December 2026. No row carries the mark “Not confirmed by the
  maintainer.” any more.

- `das_repo_url` and `das_repo_name` are unchanged. Their descriptions
  now say that they hold the links and platform names found in the
  statement, whether or not the place counts as a data repository.

- The data dictionary and the help pages describe `das_type` with one
  text for all five datasets. The validation gate stops a build in which
  `das_type` is not a factor with exactly the six levels, or in which
  the dictionary describes it in other words. The levels and their
  meanings are stated once, in `das_type_meanings()` in
  `data-raw/pipeline/shared.R`.

- The review sheets `data-raw/<dataset>-das-review.csv` list a statement
  only while it has no `das_type` and no row in the decision sheet. The
  sheets of the IWA journals show the statement in a column `das`. All
  five sheets are empty after this change.

### Personal data

- Data review
  ([\#108](https://github.com/openwashdata/washopenresearch/issues/108)):
  phone and fax numbers are no longer in the datasets. Older articles of
  the IWA journals end the affiliation with the phone and fax number of
  the author and a label for the email address. That tail is cut from
  `first_author_affiliation` and `correspondence_author_affiliation` in
  `ws`, `aqua`, `washdev` and `jwh` (1,193 cells). Seven statements in
  the `das` column of `ploswater` named the number of an ethics
  committee or a data custodian; the number now reads `[phone removed]`.
  The raw snapshots are cleaned in the same way, the scrapers no longer
  collect the numbers, and the validation gate stops a build that holds
  one. The numbers remain in earlier commits and in the releases up to
  0.6.0.
- A side effect of the same change: 475 values of
  `first_author_affiliation_country` and
  `correspondence_author_affiliation_country` that were missing now name
  a country, 425 of them in `ws`. The contact tail had kept the country
  lookup from reading them. No country that was already there changed.
- `published_year` is an integer in all five datasets. It was numeric in
  `washdev`, `ws`, `jwh` and `aqua`.
- `data-raw/data_processing.R` is a second entry to the build pipeline,
  under the file name the openwashdata review standard expects.

### Bug fixes

- `washdev`: one article of volume 13, issue 12 was in the dataset
  twice, and two rows held the title and the DOI of another article
  ([\#100](https://github.com/openwashdata/washopenresearch/issues/100)).
  Row 99226 was a second copy of article 99266 and is removed, so
  `washdev` has 1,173 articles instead of 1,174. Row 99204 held the
  title and the DOI of article 98932. It now has its own title,
  “Healthcare facility water, sanitation, and hygiene service status and
  barriers in Addis Ababa, Ethiopia”, and its own DOI,
  10.2166/washdev.2023.217, as Crossref lists them. The correction is a
  row in the new sheet `data-raw/washdev-record-fixes.csv`, and the
  removal a row in `data-raw/removed-keys.csv`, each with its reason.
  The tables above count the dataset without row 99226. The count of 78
  changed values under “Changes” and the seven articles of the last item
  below still include it.
- The validation gate now stops a build in which a `doi` or a
  `paper_url` appears on two rows, or in which a `paperid` differs from
  the one in its iwaponline.com address
  ([\#100](https://github.com/openwashdata/washopenresearch/issues/100)).
  Up to now only the key of a dataset had to be unique (`paperid`, or
  `doi` for `ploswater`), and no two datasets share a DOI. Three
  editorial items appear in more than one IWA journal, each with a DOI
  of its own, and stay as they are.
- `ploswater`: attachments of the published peer review history were
  counted as supplementary files
  ([\#102](https://github.com/openwashdata/washopenresearch/issues/102)).
  The article XML lists reviewer comments and responses to reviewers as
  supplementary material of the review history, and the scraper took
  them for files of the article. 143 articles had too many files in
  `num_supp` and `supp_url`, and 18 articles marked as having
  supplementary materials have none. The number of supplementary files
  falls from 1,888 to 1,562 and the number of articles with
  supplementary materials from 350 to 332.
- `ploswater`: `supp_file_type` held words that are no file type, such
  as “blue” or “weeks”
  ([\#102](https://github.com/openwashdata/washopenresearch/issues/102)).
  The type was read from the first bracket of a file’s caption. Now only
  the bracket that closes the caption counts. Together with the fix
  above, `supp_file_type` changes for 182 articles and
  `supp_has_data_file` for 20: 18 become missing because the article has
  no supplementary materials, and two become `TRUE`.
- `washdev`: seven articles of volume 13, issue 12 (paperid 98803,
  98841, 98932, 99074, 99077, 99204 and 99226) had a data availability
  statement and no `das_type`. Their rows in the raw snapshot have an
  empty raw `das_type`, and the build read that column only. The build
  now reads the statement where the raw value is empty, and the seven
  articles are “in paper”.

## washopenresearch 0.6.0

The first monthly data update. It adds 47 articles to `ploswater`. The
four IWA journals (`washdev`, `ws`, `jwh`, `aqua`) were not updated in
this release: since the scraper identifies itself, iwaponline.com
refuses it, and the project does not fetch with a false user agent. A
request to IWA Publishing for access is in preparation. Until access is
settled, these four datasets hold the journal issues of version 0.5.0,
and Water Supply volume 3, issue 4 stays missing from `ws`.

### Coverage

| Dataset | Updates | Articles | Years | Latest issue |
|----|----|---:|----|----|
| `washdev` | on hold | 1,174 | 2011 to 2026 | Vol. 16 Issue 6 |
| `ws` | on hold | 4,884 | 2001 to 2026 | Vol. 26 Issue 6 |
| `jwh` | on hold | 2,013 | 2003 to 2026 | Vol. 24 Issue 6 |
| `aqua` | on hold | 1,819 | 1998 to 2026 | Vol. 75 Issue 6 |
| `ploswater` | monthly | 481 | 2022 to 2026 | Vol. 5 Issue 11, published up to 2026-11-06 |
| `uncnewsletter` | frozen | 173 | 2020 to 2023 | newsletter ceased in May 2024 |
| `datapapers` | frozen | 8 | 2018 to 2025 | harvested on 23 July 2026 |

What the update command added, from `data-raw/update-log.csv`:

| Date       | Journal     | Issues added | Articles added | Finished |
|------------|-------------|-------------:|---------------:|----------|
| 2026-11-11 | `ploswater` |            4 |             47 | yes      |

### New data

- `ploswater`: 47 articles are new, 434 become 481. 45 of them were
  published between July and 6 November 2026 in volume 5 (36 research
  articles, 4 essays, 3 opinions, 2 corrections, 1 retraction and 1
  review in all 47). The other two are articles that the unsorted paging
  of the first download had skipped: 10.1371/journal.pwat.0000223
  (volume 3, issue 7) and 10.1371/journal.pwat.0000302 (volume 5, issue
  5).
- `washdev`: one article of volume 13, issue 12 that the journal added
  to the issue after the first scrape is new (paperid 99266). The
  dataset has 1,174 articles.

### Changes

- Countries: the country lookup now reads a typographic apostrophe as a
  plain one, and finds a country name at the end of an affiliation where
  a region or a postcode stands before it without a comma (“Texas United
  States of America”, “NSW 2007 Australia”). A value the lookup already
  knew is unchanged. 101 articles gain the country of the first author,
  the correspondence author or both, where it was missing before: 60 in
  `ws`, 23 in `aqua`, 13 in `jwh`, 3 in `ploswater` and 2 in `washdev`.
  No country value that was set before changed.
- `ploswater`: the statements of 10.1371/journal.pwat.0000524 and
  10.1371/journal.pwat.0000527 are classified “on request” by decision,
  recorded in the new decision sheet `data-raw/ploswater-das-fixes.csv`.
  Both restrict the data for ethical reasons and send requests to an
  ethics committee.

### Data acquisition

- The update log `data-raw/update-log.csv` records the identification
  string of a run without the contact address. The requests still carry
  the address.
- The checklist of the monthly update and `data-raw/README.md` are
  corrected after the first run: the update fetches PLOS Water only
  while the IWA journals are on hold, the release tags are fetched with
  `--force`, the packages are restored when the project library is
  empty, and each dataset’s decision sheets are listed.

### Personal data

- The git history was rewritten on 2026-10-05 to remove the author email
  addresses that the raw snapshots and the dataset exports of the
  versions before 0.4.0 carried
  ([\#94](https://github.com/openwashdata/washopenresearch/issues/94)).
  In every earlier commit the two email columns are blank and addresses
  inside text read `[email removed]@<domain>`; the datasets of 0.4.0 and
  later never had the columns, and the raw file of `uncnewsletter` lost
  them on 2026-10-04. Every commit hash changed, so a clone made before
  the rewrite has to be cloned again. The file of the Zenodo archive of
  v0.0.1, a source archive of that tag, still holds the addresses until
  Zenodo removes it on the maintainer’s request.

### Bug fixes

- `washdev`: eight articles had no author data, and their rows could not
  be told apart from a failed scrape, because the earlier scraper wrote
  the same row in both cases. All eight were scraped again with the
  scraper that writes a row only for a page it has read
  ([\#72](https://github.com/openwashdata/washopenresearch/issues/72)).

  - Article 99218 (volume 13, issue 12) was incomplete. It now has its
    nine authors, its data availability statement (“in paper”), its
    keywords and the countries of its authors.
  - The corrigendum 96121 (volume 13, issue 7) now has its six authors,
    the name and ORCID iD of its first author, and its DOI.
  - Six rows are confirmed as they were: the two letters to the editor
    30083 and 30084, the corrigendum 30156, the erratum 73058, the
    editorial 80712 and the obituary 90481. Their pages have no author
    card and no data availability statement.
  - The DOI of the letter 30084 is corrected to
    10.2166/washdev.2014.103. The title search that filled missing DOIs
    had given it the DOI of the other letter with the same title.

## washopenresearch 0.5.0

This release makes the build of the datasets reproducible and prepares
monthly data updates. The data of the six datasets of 0.4.0 changes only
through the fixes listed below, and `aqua` joins as the seventh dataset.
No new journal issues are added yet; the first monthly update follows as
0.6.0.

### Coverage

Five datasets are updated monthly from now on. `uncnewsletter` and
`datapapers` are frozen: still built with every release, no longer
updated.

| Dataset | Updates | Articles | Years | Latest issue |
|----|----|---:|----|----|
| `washdev` | monthly | 1,173 | 2011 to 2026 | Vol. 16 Issue 6 |
| `ws` | monthly | 4,884 | 2001 to 2026 | Vol. 26 Issue 6 |
| `jwh` | monthly | 2,013 | 2003 to 2026 | Vol. 24 Issue 6 |
| `aqua` | monthly | 1,819 | 1998 to 2026 | Vol. 75 Issue 6 |
| `ploswater` | monthly | 434 | 2022 to 2026 | Vol. 5 Issue 7, published up to 2026-07-06 |
| `uncnewsletter` | frozen | 173 | 2020 to 2023 | newsletter ceased in May 2024 |
| `datapapers` | frozen | 8 | 2018 to 2025 | harvested on 23 July 2026 |

### Reproducible build

- The datasets are built by a `targets` pipeline from the raw snapshots
  and decision sheets committed in `data-raw/`, with the package
  versions pinned in `renv.lock`. One command rebuilds everything:
  `Rscript data-raw/build.R`. Manual corrections moved from the code
  into decision sheets keyed on the article identifier.

- A validation gate checks every dataset before anything is written:
  documented columns, a unique key, no email addresses or credentials,
  statement text wherever a statement is flagged, UN country names, and
  no article lost since the last release.

- A workflow on GitHub rebuilds the datasets on every push and pull
  request and fails when they differ from the committed data
  (`data-raw/check_reproducible.R`).

- Zenodo files the release as a dataset in the openwashdata community,
  from the new `.zenodo.json`. The releases 0.1.0, 0.3.0 and 0.4.0 were
  never archived there.

### New features

- New dataset `aqua`: all 1,819 articles of the journal AQUA - Water
  Infrastructure, Ecosystems and Society in the journal’s online
  archive, 1998 to 2026, with the same columns as `ws` and `jwh`. 539
  articles carry a data availability statement; 529 of these map to a
  shared `das_type` and the remaining 10 keep their full text and are
  listed in `data-raw/aqua-das-review.csv`.

  The 0.4.0 notes said AQUA needed a re-scrape because its statement
  text had never been captured. That was wrong. The statements were in
  the raw snapshot all along. The build read the snapshot with guessed
  column types, the journal’s first statement sits beyond the rows a
  guess looks at, so the statement column was read as logical and came
  back empty. The build now states every column type
  ([\#52](https://github.com/openwashdata/washopenresearch/issues/52)).

### Bug fixes

- `washdev`: 33 correspondence author countries were three letter ISO
  codes (“IND”, “GBR”) in a column that otherwise holds United Nations
  country names. 32 are now the UN name. The 33rd, an affiliation in
  Taiwan, is missing, as it already was in the first author column: the
  UN names have no entry for it. The article is listed in
  `data-raw/washdev-country-review.csv`.

- `ploswater`: two articles appeared twice (10.1371/journal.pwat.0000024
  and 10.1371/journal.pwat.0000520), each as two rows identical in every
  column. The dataset now has 434 rows, one per article. The cause was a
  search query paged without a sort order.

- Credentials are removed from the text of the datasets. Where a
  statement linked a restricted Zenodo record through an access token,
  the token parameter is now dropped and the plain record URL kept; up
  to v0.4.0 the URL kept the parameter with a placeholder value and did
  not resolve (`ploswater`, one article). Where authors wrote a password
  into their statement, such as the login of an FTP site, the password
  is replaced by `[removed]` and the rest of the sentence kept
  (`ploswater` and `ws`, one statement each).

- `ws`: one data availability statement kept an author email address in
  `das_type`. The masking of addresses inside text, introduced in
  v0.4.0, skipped that column because it is a factor. The address is now
  masked there as it already was in `das`.

### Changes

- `washdev`, `ws`, `jwh`: the levels of `das_type` now list the shared
  statement types first (“available in online repository”, “in paper”,
  “on request”), followed by the statements no rule mapped. Before, the
  three types sat scattered among the statements in alphabetical order.
  Values are unchanged; code that relies on the integer codes of the
  factor needs checking.

- Credentials are removed from the raw snapshots in `data-raw/`, as they
  already were from the datasets. The download links of supplementary
  files in `washdev.csv`, `ws.csv`, `jwh.csv` and `aqua.csv` lose their
  signed query and keep the file path (1,752 links of 1,532 articles,
  all expired since August 2026). In `ploswater.csv` the access tokens
  in the URLs of one statement are dropped. A password that authors
  wrote into their statement is replaced by `[removed]` (`ploswater.csv`
  and `ws.csv`, one statement each). The scrapers apply the same rules
  to new articles. The datasets are unchanged. The git history was not
  rewritten, so commits up to and including v0.4.0 still hold these
  values.

- The raw snapshots (`washdev.csv`, `ws.csv`, `jwh.csv`, `aqua.csv` and
  `ploswater.csv`) no longer have the columns `first_author_email` and
  `correspondence_author_email`, and the scrapers no longer collect
  author email addresses. Contact addresses that some article pages
  print after the affiliation are masked in the same way as in the
  datasets (`washdev.csv` 10 articles, `aqua.csv` 4), and the scraper
  masks them in new articles. No other value in the snapshots changed,
  and the datasets are unchanged.

  The git history was not rewritten. Commits up to and including v0.4.0
  still hold the removed values, and the archive of v0.0.1 on Zenodo
  holds the email columns of `washdev.csv`. Addresses that authors wrote
  inside a data availability statement stay in the raw statement text,
  which is the published statement, and are masked in the datasets as
  before.

### Data acquisition

- The scraper of the IWA journals is incremental. A run lists the
  journal issues again from the newest known publication year, scrapes
  the issues that are missing from the raw snapshot, and reads the two
  most recent issues again to fetch articles that were added late. An
  issue that the site lists before its articles are online is asked for
  again on the next run. The functions that decide what a run fetches
  are tested without network.

- The scraper stores an issue complete or not at all, and writes no row
  for an article whose page was not read. A page counts as read only
  when the site served the kind of page that was asked for. Its “Not
  Found” page loads completely too and was taken for an article without
  authors, statement or supplement, or for an issue without articles.

- `washdev` is scraped by the same scraper as `ws`, `jwh` and `aqua`
  (`data-raw/iwa_scraping.R`). The separate
  `data-raw/washdev_scraping.R` and the runner
  `data-raw/run_iwa_scrapes.R` are removed. The old washdev scraper read
  a throttled page as “no more issues” and stored an article that failed
  to load as an empty row. The index column that the first Python
  scraper left in `data-raw/washdev.csv` is removed. The dataset
  `washdev` is unchanged.

- The signed download links of supplementary files, which work for about
  three weeks, are written to `data-raw/private/`, which is not
  committed. `data-raw/suppfiles_download.R` reads them there.

- One command runs the monthly acquisition for every live source:
  `Rscript data-raw/update_sources.R`. It runs the four IWA journals in
  sequence with a cooldown, then PLOS Water, each as its own R process.
  A source that fails does not stop the others, and
  `data-raw/update-log.csv` records per journal and run how many journal
  issues and rows were added.

- The PLOS Water downloader can run incrementally. It failed on the
  second run, because it read the existing snapshot with guessed column
  types and could not combine the publication date with the new rows. It
  now pages the search in a fixed sort order and keeps one row per DOI.
  The two repeated rows are removed from `data-raw/ploswater.csv`; the
  dataset has been without them since the fix listed above. The unsorted
  paging had also skipped two articles (10.1371/journal.pwat.0000223 and
  10.1371/journal.pwat.0000302). They enter the dataset with the next
  data update.

- A workflow opens an issue on the 5th of each month with the checklist
  of the monthly data update (`data-raw/monthly-data-update.md`).

### Documentation

- The help pages and the README say which datasets are updated monthly
  and which are frozen, and the README has a coverage table that is
  computed from the datasets.

- `uncnewsletter`: the `citations` column is now described in the help
  page and the data dictionary. It has been in the dataset since its
  first release without documentation. The source of the counts is not
  recorded.

## washopenresearch 0.4.0

### Breaking changes

- The scraped author email addresses are removed from every dataset. The
  columns `first_author_email` and `correspondence_author_email` no
  longer exist in `washdev`, `ploswater`, `uncnewsletter`, `ws` or
  `jwh`. They were published up to and including v0.3.0. The addresses
  are personal data and earn nothing analytically, since the research
  questions use author country, `das_type`, keyword frequency and
  supplementary counts. A CC BY table of corresponding author addresses
  is a ready-made mailing list, which is the concrete harm. The
  addresses remain in `data-raw/` for provenance; code that read either
  column needs updating. Addresses that authors wrote into the
  statements themselves are masked in place, keeping the domain so the
  statement still reads correctly (52 statements across the five
  datasets).

- The flat-file exports in `inst/extdata/` are no longer built into the
  installed package. They are still generated and still live in the
  repository and the Zenodo deposit, but shipping a CSV and an XLSX per
  dataset for six datasets would push the built tarball past the 5 MB
  CRAN guidance. Calls to
  `system.file("extdata", ..., package = "washopenresearch")` no longer
  resolve; read the datasets directly instead, for example `data(ws)`.
  `inst/CITATION` is unaffected and still ships, so
  `citation("washopenresearch")` is unchanged.

- Access tokens are stripped from repository URLs. A few statements
  carried a Zenodo pre-signed link (`?token=<JWT>`) granting access to
  an otherwise restricted record; the token is replaced and the record
  URL kept, following the same reasoning as the expired Silverchair
  signatures in
  [\#10](https://github.com/openwashdata/washopenresearch/issues/10).

### New features

- Two new datasets covering the remaining IWA journals scraped in the
  same run as `washdev`
  ([\#32](https://github.com/openwashdata/washopenresearch/issues/32)-#34).
  `ws` holds all 4,884 articles of Water Supply from 2001 to 2026, and
  `jwh` holds all 2,013 articles of the Journal of Water and Health from
  2003 to 2026, both collected with `data-raw/iwa_scraping.R` and
  sharing the `washdev` schema. Together with `washdev` and `ploswater`
  this takes the corpus to 8,403 screened articles. Data availability
  statements were mapped to the shared `das_type` levels for 1,596 of
  1,623 statements in `ws` and 717 of 733 in `jwh`; the unmapped tail
  keeps the full statement text and is listed in
  `data-raw/ws-das-review.csv` and `data-raw/jwh-das-review.csv`
  ([\#12](https://github.com/openwashdata/washopenresearch/issues/12)).

- A fourth IWA journal, AQUA, was scraped in the same run but is not
  exported. 539 of its 1,819 rows carry `has_das` TRUE while `das` and
  `das_type` are empty, so the statement text was never captured and the
  dataset’s central variable would ship empty. It needs a re-scrape
  first.

- Yash Dubey is added as an author
  ([\#31](https://github.com/openwashdata/washopenresearch/issues/31)).
  The contribution predates the R port: the Selenium-based scraper and a
  washdev data update, committed in December 2024 under the GitHub
  Action identity, which is why it was missed when the author list was
  last reviewed.

## washopenresearch 0.3.0

### New features

- New function
  [`das_in_paper_support()`](https://openwashdata.github.io/washopenresearch/reference/das_in_paper_support.md)
  classifies how a “data in paper” data availability statement is backed
  by the recorded supplement fields
  ([\#47](https://github.com/openwashdata/washopenresearch/issues/47)).
  The modal claim “all relevant data are included in the paper or its
  supplementary information” splits into `"no supplement"` (the claim
  rests on the printed tables alone), `"unstructured supplement"` (pdf
  or images only), `"structured supplement"` (docx, xlsx and similar),
  and `"open supplement"` (csv, txt, json, xml). Across washdev and the
  three IWA journal snapshots (2,599 claims), 71.5% have no supplement,
  26.5% a structured one, 2.1% an unstructured one, and none an open
  format. `data-raw/das_in_paper_support.R` reproduces the summary in
  `data-raw/das-in-paper-support-summary.csv`. A follow-up cross-check
  against OpenAlex article types
  (`data-raw/das_in_paper_article_types.R`, committed DOI-to-type
  lookup) shows the no-supplement claims are almost entirely substantive
  research articles: only 0.5% are front matter or reviews, so the
  article-type filter proposed in
  [\#47](https://github.com/openwashdata/washopenresearch/issues/47)
  does not shrink the population. Verifying the remaining 1,847 bare
  claims requires reading the articles’ tables.
- Supplement content audit
  ([\#47](https://github.com/openwashdata/washopenresearch/issues/47)
  tier 3): the 741 supplementary files of the IWA snapshots whose
  pre-signed CDN links were still valid were downloaded (checksummed
  manifest in `data-raw/suppfiles/manifest.csv`; the signatures lapse
  2026-08-18 to 2026-08-30, so 572 further links were already dead) and
  classified with transparent structural heuristics
  (`data-raw/suppfiles_parse.R`: pandoc-converted docx tables,
  readxl/xlsx sheet metrics). Of the 290 in-paper claims whose
  structured supplement was in hand, 54% share prose only, 21% summary
  tables, and 20% tables shaped like observations
  (`data-raw/das_in_paper_suppfile_audit.R`). xlsx files are the
  exception: 25 of 29 hold observation-shaped sheets. Heuristics are
  recorded per file and await validation against a manual sample.
- New scripted acquisition pipeline for a fourth dataset, `datapapers`,
  covering WASH-related data papers in seven dedicated data journals
  (Scientific Data, Data in Brief, Gates Open Research, F1000Research,
  GigaScience, GigaByte, and Data (MDPI))
  ([\#28](https://github.com/openwashdata/washopenresearch/issues/28)).
  The pipeline lives in `data-raw/01_datapapers_acquire.R`
  (Crossref/Europe PMC harvest with a committed raw snapshot),
  `data-raw/02_datapapers_screen.R` (relevance screening captured in a
  committed decision sheet keyed on DOI), and
  `data-raw/03_datapapers_process.R` (harmonisation to the shared schema
  and export). The first harvest and screening round yielded 8 papers,
  shipped as the new `datapapers` dataset with CSV and XLSX exports in
  `inst/extdata/`.

### Minor improvements and fixes

- `datapapers` now carries the repository links its papers deposit to:
  `data_repo_url` and `data_repo` were NA for all 8 papers because the
  Crossref relation metadata was empty and the fallback planned for
  [\#27](https://github.com/openwashdata/washopenresearch/issues/27)
  never ran. The links were verified against Crossref relations,
  DataCite resource types, and the articles’ availability sections, and
  are recorded in `data-raw/datapapers_repo_fixes.csv`, applied during
  processing. Seven papers use general repositories (GBIF, IEEE
  DataPort, Figshare, Dryad, NCBI BioProject, Zenodo); none uses a WASH
  sector platform.
- Expired pre-signed CDN links in `washdev$supp_url` are rewritten to
  stable DOI URLs, and Google Scholar alert redirects in
  `uncnewsletter$paper_url` are decoded to their target URLs
  ([\#10](https://github.com/openwashdata/washopenresearch/issues/10)).
  The 343 Silverchair links carried a January 2024 expiry, and the
  high-entropy signature tokens tripped secret scanners; the article DOI
  is recovered from the link path, so no re-collection is needed. Two
  helpers in `data-raw/helpers.R`, `canonicalize_silverchair_url()` and
  `decode_scholar_redirect()`, do the rewrites reproducibly.
- The list-column collapsing helper and shared country-cleaning steps
  moved to `data-raw/helpers.R`, sourced by all processing scripts.
- `data-raw/README.md` documents the run order and provenance of every
  committed snapshot and decision sheet.

## washopenresearch 0.2.0

### New features

- New dataset `ploswater` with all 436 articles of the journal PLOS
  Water from its first volume (2022) to July 2026, collected through the
  public PLOS API
  ([\#14](https://github.com/openwashdata/washopenresearch/issues/14)).
  Beyond the shared schema it records `das_repo_url` (links and dataset
  DOIs in the data availability statement), `das_repo_name` (the
  recognized repository behind them), `article_type`, and
  `publication_date`
  ([\#15](https://github.com/openwashdata/washopenresearch/issues/15)).
  Data availability statements are mandatory at PLOS: all 333 research
  articles carry one, and 177 articles link out to a data location.
- `washdev` now covers volume 1 (2011) through volume 16 issue 6
  (June 2026) with 1173 observations, up from 932
  ([\#12](https://github.com/openwashdata/washopenresearch/issues/12)).
  The 241 new rows cover volumes 14 to 16.
- `washdev` gains a `doi` column, filled for the newly scraped articles;
  earlier rows will be backfilled via Crossref
  ([\#20](https://github.com/openwashdata/washopenresearch/issues/20)).
- Data acquisition is now fully R. The washdev scraper was ported from
  Python/Selenium to `data-raw/washdev_scraping.R` using chromote and
  rvest, with incremental updates
  ([\#11](https://github.com/openwashdata/washopenresearch/issues/11)).
  The Python tooling in `inst/python/`, including a 17 MB chromedriver
  binary, was removed
  ([\#17](https://github.com/openwashdata/washopenresearch/issues/17)).

### Bug fixes

- The manual supplement-type corrections for `uncnewsletter` were
  indexed against `washdev` paperids and landed on the wrong rows, and
  `correspondence_author_affiliation_country` was never cleaned because
  the cleaned values were written into
  `first_author_affiliation_country`, overwriting it. Both are fixed and
  `uncnewsletter` was regenerated; country values changed on 56 rows and
  supplement types on 16 rows
  ([\#13](https://github.com/openwashdata/washopenresearch/issues/13)).
- Two author names in `washdev` (for example “Inês Freire Machete”)
  carried Mac Roman bytes that made the xlsx export fail; the raw data
  is repaired at read time
  ([\#13](https://github.com/openwashdata/washopenresearch/issues/13)).
- `.Rbuildignore` excluded the whole `inst/` directory from the built
  package, so `citation("washopenresearch")` and the `inst/extdata`
  files were missing from installed packages. The rule is now scoped
  correctly
  ([\#17](https://github.com/openwashdata/washopenresearch/issues/17)).

### Minor improvements

- The data dictionary and roxygen documentation use the actual variable
  names `first_author_affiliation_country` and
  `correspondence_author_affiliation_country` for `washdev` (previously
  documented as `*_affiliation_region`) and document the `url_source`
  and `doi` variables. The `uncnewsletter` dictionary entry for
  `issue_url` is corrected from “Volume number of the journal” (integer)
  to the newsletter issue URL (character).
- `uncnewsletter` is documented as a frozen source: the newsletter
  ceased publication in May 2024
  ([\#17](https://github.com/openwashdata/washopenresearch/issues/17)).
- For newly scraped `washdev` rows, mixed supplementary file types are
  recorded as ” & “-joined lists (one type per file) instead of the
  literal”misc”, which previously required manual repair.
- Data values that no cleaning rule could resolve are written to review
  files under `data-raw/` (`*-das-review.csv`, `*-country-review.csv`)
  instead of being fixed by hand, so every correction stays in
  reproducible R code
  ([\#12](https://github.com/openwashdata/washopenresearch/issues/12),
  [\#15](https://github.com/openwashdata/washopenresearch/issues/15)).

## washopenresearch 0.1.0

### Breaking changes

- `washdev` and `uncnewsletter` no longer contain list-columns
  ([\#8](https://github.com/openwashdata/washopenresearch/issues/8)).
  The multi-value variables `supp_file_type`, `supp_url`,
  `das_repo_url`, and `keywords` are now character columns in which
  multiple values are separated by `"; "`. Flat-file exports such as
  [`write.csv()`](https://rdrr.io/r/utils/write.table.html) now work
  directly on both datasets. Code that used
  [`tidyr::unnest()`](https://tidyr.tidyverse.org/reference/unnest.html)
  or [`unlist()`](https://rdrr.io/r/base/unlist.html) on these columns
  should split the strings instead, for example with
  `tidyr::separate_rows(supp_file_type, sep = "; ")` or
  `stringr::str_split(keywords, "; ")`.
- `Depends` was raised from R (\>= 2.10) to R (\>= 3.5), required by the
  serialization format of the regenerated data files.

### Minor improvements and fixes

- The CSV and XLSX exports in `inst/extdata/` now show multi-value cells
  as `"; "`-separated strings instead of R code literals such as
  `c("pdf", "docx")`.
- The variable descriptions in the package documentation and the data
  dictionary describe the new delimited format and the correct variable
  types.
- The article “Missed Opportunity: where is WASH research data gone?”
  uses
  [`tidyr::separate_rows()`](https://tidyr.tidyverse.org/reference/separate_rows.html)
  in place of
  [`tidyr::unnest()`](https://tidyr.tidyverse.org/reference/unnest.html)
  to expand `supp_file_type`.
- The word cloud figure in the README has alt text.

## washopenresearch 0.0.1

- Initial release with the `washdev` and `uncnewsletter` datasets on
  data availability statements in WASH research publications.
