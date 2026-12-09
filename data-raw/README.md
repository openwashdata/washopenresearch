# data-raw: pipeline and provenance

This directory contains everything needed to rebuild the package datasets
from their sources. The work is split into two stages with a hard line
between them.

| Stage | What it does | Needs network | How it runs |
|---|---|---|---|
| Acquisition | Fetches articles from the journals and writes the raw snapshots | yes | by hand, one command for all sources |
| Build | Turns the committed raw snapshots and sheets into the package datasets, the exports and the review sheets | no | `targets` pipeline |

The build never fetches anything, so it gives the same result on any
machine, and continuous integration can run it.

All scripts are run **from the package root** and are non-interactive.

## Run order

1. Acquisition, when new articles are wanted:
   `caffeinate -i Rscript data-raw/update_sources.R ploswater` (see
   "Acquisition"; the four IWA journals are on hold). The run adds to the
   raw snapshot of each source it is given.
2. `Rscript data-raw/build.R`: rebuilds the datasets, exports and review
   sheets from the snapshots and sheets.
3. Read the review sheets. To act on a row, add it to a decision sheet and
   run the build again.
4. `Rscript data-raw/check_reproducible.R`, after committing the rebuilt
   data: confirms the committed datasets follow from the committed inputs.

## Build

``` sh
Rscript data-raw/build.R
```

This rebuilds whatever is out of date and writes:

- `data/<dataset>.rda`, the dataset the package ships
- `inst/extdata/<dataset>.csv` and `.xlsx`, the flat-file exports
- `data-raw/<dataset>-das-review.csv` and `-country-review.csv`, the review
  sheets of `washdev`, `ws`, `jwh`, `aqua` and `ploswater` (see below)

Only targets whose inputs changed are rebuilt, and a file is rewritten only
when its content changes, so a build on a fresh clone leaves `git status`
clean. A changed `renv.lock` counts as a changed input of every dataset.

The pipeline is defined in `_targets.R` at the package root; its functions
live in `data-raw/pipeline/`, one build function per dataset.

| Dataset | Raw snapshot | Sheets it reads | Build function |
|---|---|---|---|
| `washdev` | `washdev.csv` | `washdev-country-fixes.csv`, `washdev-supp-type-fixes.csv`, `washdev-das-fixes.csv`, `washdev-doi-backfill.csv`, `washdev-record-fixes.csv` | `build_iwa()` |
| `ws` | `ws.csv` | `ws-das-fixes.csv` | `build_iwa()` |
| `jwh` | `jwh.csv` | `jwh-das-fixes.csv` | `build_iwa()` |
| `aqua` | `aqua.csv` | `aqua-das-fixes.csv` | `build_iwa()` |
| `ploswater` | `ploswater.csv` | `ploswater-das-fixes.csv` | `build_ploswater()` |

After a build that changed a dataset, finish the package integration:
`devtools::document()`, run `Rscript data-raw/build_pages.R` (it builds `README.md` and `index.md`), and update the counts in the
`Description` field of `DESCRIPTION` if needed.

### Validation gate

Every built dataset passes through `validate_dataset()` before anything is
written. The build stops, naming every broken rule, when a dataset

- has columns that differ from `dictionary.csv`,
- repeats a key (`paperid`, or `doi` for `ploswater`),
- repeats a `doi` or a `paper_url`, or has a `paperid` that differs from
  the one in its iwaponline.com address (one article, one row; an article
  without a DOI is not counted),
- holds a list column, an email column, an email address inside text, or
  an access token in a URL,
- flags an article as having a data availability statement without the
  statement text,
- has a `das_type` that is not a factor with exactly the six levels in
  their fixed order (see "The six levels of `das_type`"), or a data
  dictionary that describes `das_type` in other words than
  `das_type_description()`,
- has a country value that is not a UN country name, or
- lost an article that was in the last release. An article may only leave a
  dataset through a row in `removed-keys.csv` (dataset, key, reason). The
  build of the four IWA datasets takes the listed articles out as its last
  step, so the same row removes the article and lets the gate accept the
  loss. The sheet holds one row: `washdev` 99226, a second copy of article
  99266.

The last release is the nearest version tag in the history of the current
commit, so the build needs the tags: `git fetch origin --tags --force`. The
`--force` matters in a clone that still has the tags from before the
history rewrite of 2026-10-05. Without it git refuses to move them, and the
build stops with "No release tag found".

The rules are tested in `data-raw/tests/`; run them with
`Rscript data-raw/run_tests.R`.

### Checking reproducibility

``` sh
Rscript data-raw/check_reproducible.R           # against HEAD
Rscript data-raw/check_reproducible.R v0.4.0    # against a tag
```

Rebuilds every dataset and compares it with `data/<dataset>.rda` as
committed at the git ref. It exits with status 1 and prints the differences
when a dataset does not match, or when `data/` holds a dataset the pipeline
does not build.

## Acquisition

``` sh
caffeinate -i Rscript data-raw/update_sources.R ploswater
```

This one command is the monthly acquisition. For now it is run for PLOS
Water only, because the four IWA journals are on hold (next section).
Without a source name the command runs the four IWA journals one after the
other, with a cooldown of five minutes in between, then PLOS Water.
`caffeinate -i` keeps the Mac awake. A PLOS Water increment of 50 articles
takes 25 minutes, and a run of the IWA journals takes hours when many
articles are new. Naming sources runs a subset, for example
`Rscript data-raw/update_sources.R jwh ploswater`.

### IWA journals on hold

Since 2026-10-05 the four IWA journals (`washdev`, `jwh`, `aqua`, `ws`) are
not updated. iwaponline.com serves its challenge page to the scraper since
the scraper identifies itself (#78), and the project does not fetch with a
false user agent. A request to IWA Publishing for access is in
preparation. Until access is settled, the monthly update runs
`update_sources.R ploswater`, the four snapshots stay as they are, and the
datasets of these journals keep the articles of version 0.5.0. Do not run
the IWA scraper to see whether the site lets it through: every attempt
sends requests the site has refused. When permission arrives, remove this
section and the source name from the commands above and in
`monthly-data-update.md`.

| Source | Scraper, run by the update command | Raw snapshot |
|---|---|---|
| Journal of Water, Sanitation and Hygiene for Development, Journal of Water and Health, AQUA, Water Supply | `iwa_scraping.R <washdev\|jwh\|aqua\|ws>` | `washdev.csv`, `jwh.csv`, `aqua.csv`, `ws.csv` |
| PLOS Water | `ploswater.R` | `ploswater.csv` |

Each scraper runs as its own R process, because the IWA scraper and the PLOS
Water downloader define helper functions with the same names. A source that
fails does not stop the others. Its failure is printed, and the command
exits with status 1 at the end. Run the command again to continue; every
scraper picks up where it stopped.

`update-log.csv` gets one row per journal and run: `date`, `journal`,
`issues_added`, `rows_added`, `finished` (`FALSE` when the scraper
stopped with an error or could not read every page) and `user_agent` (the
string the run identified with, without the contact address). For PLOS
Water, which has no numbered table of contents to visit, `issues_added`
counts the volume and issue pairs that are new in the snapshot. The release
notes of a monthly update take their rows from it.

The IWA scraper drives a headless Chrome session, because iwaponline.com
blocks plain HTTP clients and throttles bursts of requests. It runs slowly
by design.

A run of the IWA scraper is incremental:

- It lists the journal's issues again from the newest known publication
  year and merges them into the cached manifest (`<journal>_issues.csv`).
  A year whose issue list does not load holds the manifest back, so the
  next run asks for it again.
- It scrapes every issue that is in the manifest but not in the raw
  snapshot. That covers new issues and issues an earlier run lost.
- It reads the two most recent numbered issues in the snapshot again and
  fetches the articles that were added late.
- An issue is stored complete or not at all. When a page does not load, or
  loads as something other than the page asked for (the site's "Not Found"
  page, for example), nothing of the issue is stored, the run exits with
  status 1, and the next run tries again. No row is written for an article
  that was not read.
- An issue without articles is logged as permanently empty
  (`<journal>_empty_issues.log`) only once it is two years older than the
  newest volume, because the site lists an issue before its articles are
  online.

The functions that decide what a run fetches are in `scrape_plan.R` and are
tested without network in `data-raw/tests/`. The snapshot is read as text
and written back after every issue that added articles, so the rows already
in it do not change and an interrupted run can be started again.

The download links of supplementary files on iwaponline.com are signed and
work for about three weeks. The raw snapshot keeps the file path only. The
signed links go to `data-raw/private/<journal>-signed-supp-links.csv`,
which is not committed, and `suppfiles_download.R` reads them there.

The PLOS Water downloader needs no browser. It lists all articles through
the PLOS search API, in a fixed sort order, downloads the XML of those whose
DOI is not in the snapshot yet, and appends them. The snapshot holds one row
per DOI.

The datasets `uncnewsletter` and `datapapers` were removed after version
0.6.0, together with their raw inputs, sheets and scripts. All of it is in
the git history and in the release
<https://github.com/openwashdata/washopenresearch/releases/tag/v0.6.0>.

### Identification, pacing and robots.txt

Every client identifies the project:
`washopenresearch/<version> (https://github.com/openwashdata/washopenresearch; <contact>)`,
built by `client_user_agent()` in `data-raw/client.R` from the version in
`DESCRIPTION` and the address in `WASHOPENRESEARCH_CONTACT`. The PLOS Water
downloader sends it as its user agent. The IWA scraper appends it to the
headless browser's own user agent, which stays as it is and says
HeadlessChrome. The update command refuses to start when the address is
unset, and records the string in `update-log.csv` with every row. The log
is committed, so it gets the string without the address
(`without_contact()` in `data-raw/scrape_plan.R`): the project name, the
version and the repository address.

Before the first request of a run, each host's `robots.txt` is read once
(`host_policy()`): the paths the run visits are checked for this client, a
disallowed path stops the run with the rule quoted, and a `Crawl-delay`
becomes the minimum pause between requests to that host. On 2026-10-04,
iwaponline.com allowed the issue and article paths and set no delay;
journals.plos.org allowed the article file path and set a delay of 30
seconds, so a PLOS Water increment fetches one article every 30 seconds (a
few per month; a full download from nothing would take four hours);
api.plos.org has no robots.txt, and its published limit of 300 requests per
hour is far above the five a run needs.

Pacing: the IWA scraper pauses a jittered 8 to 15 seconds between pages
(`IWA_PAUSE_RANGE`), 1 to 3 seconds after each load, and five minutes
between journals (`IWA_COOLDOWN`); the PLOS Water downloader pauses one
second between search pages and the crawl delay between article files;
every other client waits one second between requests unless a published
limit says more.

If a site refuses the identified client, the run fails and says so. There
is no fallback user agent and no workaround.

What a scraper writes is already clean: an address inside a statement or
an affiliation is masked to `[email removed]@<domain>` and credentials in
links are dropped before the row reaches the raw snapshot, so the
snapshots hold no personal address at any commit (#94).

## Environment

The build pipeline and the scrapers run against the package versions pinned
in `renv.lock`. The lockfile covers only those scripts (the allowlist is in
`.renvignore`); packages used for the README, the vignettes or the analysis
scripts are not locked.

No `.Rprofile` autoloader is committed. Starting R in this repository uses
your normal library, so `R CMD check`, r-universe builds and devtools
sessions are unaffected. Scripts that need the pinned packages call
`renv::load()` before attaching anything, and the pipeline refuses to run
without it.

Restore the pinned packages once after cloning, and again whenever
`renv.lock` changes. renv keeps the library of a project under a name
derived from the path of the clone and the R version, so a clone that was
moved, or a new R version, starts with an empty library and needs the
restore too. `Rscript -e 'renv::load(); renv::status()'` tells: it lists
the packages that are recorded but not installed.

``` sh
Rscript -e 'renv::load(); renv::restore()'
```

Run every renv command after `renv::load()`, as above. Without it,
`renv::restore()` and `renv::snapshot()` act on your global library. Do not
run `renv::activate()` or `renv::init()`: both write the autoloader this
repository leaves out.

After a pipeline or scraper script starts using a new package, update the
lockfile:

``` sh
RENV_LOCKFILE_VERSION=1 Rscript -e 'renv::load(); renv::snapshot()'
```

`RENV_LOCKFILE_VERSION=1` keeps the compact lockfile format (package,
version, source, hash). The default format copies each package's full
`DESCRIPTION` into the lockfile, including author and maintainer email
addresses, which do not belong in this repository.

### Environment variables

Set them in `~/.Renviron`. Nothing is read from the repository, and no
address or key is committed; a test in `data-raw/tests/` scans the scripts
for both.

| Variable | Read by | Purpose, where to get it |
|---|---|---|
| `WASHOPENRESEARCH_CONTACT` | every client (`client.R`): the scrapers, the update command, the Crossref and OpenAlex scripts | the contact address in the user agent and in Crossref's polite pool. Required; nothing is fetched without it |
| `OPENALEX_API_KEY` | `das_in_paper_article_types.R`, the coverage assessment scripts | a registered OpenAlex key lifts the free daily budget (https://openalex.org) |
| `OPENPOLICYFINDER_KEY` | `coverage-assessment/pull_oa_policies.R` | the Jisc Open Policy Finder API key (https://openpolicyfinder.jisc.ac.uk) |
| `IWA_PAUSE_RANGE` | `iwa_scraping.R` | "min,max" seconds between page fetches, default `8,15` |
| `IWA_COOLDOWN` | `update_sources.R` | seconds between two IWA journals, default 300 |
| `BACKFILL_DOIS_OVERWRITE` | `backfill_dois.R` | `yes` to rewrite the frozen DOI backfill sheet |

The routes of the article-level dataset (#76) add their keys to this table
as they arrive.

## Sheets

Three kinds of CSV sheet sit next to the raw snapshots. They differ in who
writes them.

| Kind | Written by | Read by the build | Files |
|---|---|---|---|
| Decision sheet | a person | yes | `*-fixes.csv` |
| Frozen input | a script, once | yes | `washdev-doi-backfill.csv` |
| Review sheet | the build | no | `*-das-review.csv`, `*-country-review.csv` |

**Decision sheets** hold manual corrections, one row per article, keyed on
`paperid` (or on `doi` for `ploswater`). A filled cell
replaces the built value; an empty cell means no decision for that column.
The build stops when a sheet repeats a key or names an article the dataset
does not have.

Which sheet takes which decision:

| Dataset | Country of an affiliation | `das_type` of a statement | Other |
|---|---|---|---|
| `washdev` | `washdev-country-fixes.csv` | `washdev-das-fixes.csv` (`paperid`, `das_type`, `reason`) | `washdev-supp-type-fixes.csv`, `washdev-record-fixes.csv` (`paperid`, `title`, `doi`, `reason`) |
| `ws`, `jwh`, `aqua` | none | `<dataset>-das-fixes.csv` (`paperid`, `das_type`, `reason`) | none |
| `ploswater` | none | `ploswater-das-fixes.csv` (`doi`, `das_type`, `reason`) | none |

`washdev-record-fixes.csv` corrects the title and the DOI of an article
that the scraper read wrongly into the raw snapshot, which cannot be
fetched again while the IWA journals are on hold. It is applied before
every other sheet, and a DOI it sets keeps the DOI backfill out. Every row
needs a `reason` that names the source of the corrected values.

Where the table says "none", a review row can only be settled by a rule in
the pipeline code or by adding a sheet of that kind for the dataset.

The `*-das-fixes.csv` sheets of the five datasets work the same way:

- `das_type` must be one of the six levels or the reserved value `none`.
  The build stops on any other value.
- An empty `das_type` records that the statement was read and fits none of
  the six levels. The built value stays, which for a statement on a review
  sheet is a missing `das_type`, and the article leaves the review sheet.
- `none` takes away a level that a rule gives: the `das_type` of the
  article becomes missing. It is for a statement that a rule maps to a
  level and that fits none of them, for example a statement whose only
  link leads to an earlier publication. An empty cell cannot say this,
  because it keeps the built value.
- `reason` says in a sentence why the statement was decided so. Every row
  needs one.
- A statement that places data of the study in more than one place gets
  the level of the most open place, in this order: "available in online
  repository", "available online outside a repository", "in paper", "on
  request", "not shareable". A place counts when the statement says that
  data of the study are there. Code, model files, presentations, the
  contact page of a review board and a form for access do not count.
  Decide a second statement of the same kind the same way, or write into
  `reason` why it differs.
- A reason that starts with "Not confirmed by the maintainer." marks a
  level that was proposed and is built, and that the maintainer has not
  confirmed yet. To confirm or change such a row, edit its `das_type` and
  its `reason` and run the build again.
  `grep "Not confirmed" data-raw/*-das-fixes.csv` lists the open rows.

### The six levels of `das_type`

Every dataset has the same six levels of `das_type`, in the same order:
"in paper", "on request", "available in online repository",
"available online outside a repository", "not shareable" and
"no data generated". They are stated once, with their
meanings, in `das_type_meanings()` in `pipeline/shared.R`. The factor of
every dataset, the check of the decision sheets, the validation gate and
the description of `das_type` in `dictionary.csv` are all taken from there.
The rules of a dataset map a statement to a level, and a decision sheet
row settles a statement the rules cannot. A statement that fits no level
has a missing `das_type`; its text is in `das`. No dataset holds a
statement as a value of `das_type`.

For the IWA journals the rules read the raw `das_type` column of the
snapshot. Where a row has a statement and an empty raw `das_type`, the
rules read the statement in `das`. Seven `washdev` rows of volume 13,
issue 12 are such rows.

The standard sentence of IWA Publishing "Data cannot be made publicly
available; readers should contact the corresponding author for details."
is "not shareable". It says the data cannot be shared and offers none.
A statement that adds something to the sentence, such as an offer of data
on request, is "on request" by the rules and is settled in the decision
sheet where that reading does not fit.

### Repository or online outside a repository

"available in online repository" means that the authors deposited the data
of the study in a data repository. "available online outside a repository"
covers two kinds of statements: the authors' own data outside a data
repository (GitHub or a similar platform alone, a file sharing link), and
public third party sources the authors did not deposit to (portals of
governments, agencies and survey programmes).

`data-repositories.csv` is the host list that settles which place is
which. It is a tracked input of the pipeline, so an edited row rebuilds
the datasets.

| Column | Holds |
|---|---|
| `pattern` | a regular expression, matched against the statement and its links in lower case |
| `kind` | `host`, `doi prefix` or `name` (a repository named without a link, such as "GenBank") |
| `repository` | the name of the repository or website |
| `counts` | `yes` for a data repository the authors deposit in, `no` for any other place |
| `re3data_id` | the identifier at <https://www.re3data.org>, where one was found by name |
| `evidence` | why the row counts or does not count |

- A registration at re3data is evidence and not the rule. re3data also
  lists GitHub, the DHS Program and portals of agencies, which do not
  count here, because the authors of an article did not deposit there.
- Only the rows with `counts` = `yes` change what the build does. A link
  that matches none of them is a place outside a repository, whether or
  not a `no` row names it. The `no` rows record that a host was read and
  judged.
- `classify_online_location()` in `pipeline/shared.R` applies the list. A
  statement that names a place that counts is "available in online
  repository", also when it names other places as well. A statement with
  any other link, a bare domain or the name of a code hosting or file
  sharing platform is "available online outside a repository".
- For the IWA journals the split applies to the statements that the
  journal rules map to "available in online repository". A statement that
  consists of the standard sentence "All relevant data are available from
  an online repository or repositories" and names no place keeps
  "available in online repository": `das_type` records what the statement
  says.
- For `ploswater` the order of the rules is: no data generated, online
  repository, in paper, on request, not shareable, online outside a
  repository. A statement with a link reaches the last rule only when no
  rule before it caught the statement.
- An evidence text that starts with "Not confirmed by the maintainer."
  marks a verdict that is built and not confirmed yet. To change a
  verdict, edit `counts` and run the build again. A decision sheet row of
  an article wins over the host list, so check the sheets for rows of the
  same host.
- A data repository that is not on the list yet gives "available online
  outside a repository" for its articles. When a new article names a host
  that the list does not have, add a row for it.

**The frozen input** holds the Crossref DOI matches of `washdev`, written
by `backfill_dois.R`. The script refuses to run again, because it would
overwrite the sheet and keep matches for the few rows still without a DOI
only. Setting `BACKFILL_DOIS_OVERWRITE=yes` lifts the refusal.

**Review sheets** list what the automatic steps could not resolve: data
availability statements that have no `das_type` and no row in the
dataset's `*-das-fixes.csv`, and affiliations whose country could not be
standardised. The country lookup
(`to_un_country_name()` in `helpers.R`) takes a value it knows as it is.
For a value it does not know it reads typographic apostrophes as plain
ones, and then looks for a country name at the end of the value, which
settles an affiliation whose last comma is missing or whose country
follows a postcode. Nothing is reclassified silently.
To act on a row, add a decision to a decision sheet and rebuild; never edit
a review sheet, the next build overwrites it.

## Design principles

- **Everything starts from a script.** The acquisition query itself is code,
  so anyone can re-run it and diff the committed snapshot.
- **Snapshots are committed.** API results and scrapes change over time; the
  committed snapshot is the reproducible input for the build.
- **Manual decisions live in data files, not code.** Corrections are rows in
  a decision sheet keyed on an article identifier, so a correction cannot
  land on the wrong article when rows are added or reordered.
- **Column types are stated, never guessed.** Every raw snapshot and sheet is
  read with explicit column types, and a cell that does not parse stops the
  build. A guessed type once read a statement column as logical and dropped
  539 statements.
- **No list-columns in saved objects** (issue #8): multi-value fields are
  collapsed to `"; "`-delimited strings via `collapse_list_col()` before a
  dataset is saved.
- **No author contact addresses.** The raw snapshots have had no author
  email columns since version 0.5.0, and the scrapers do not collect them.
  A contact address printed after an affiliation is masked when it is
  scraped. The git history was rewritten on 2026-10-05 to remove the
  author email addresses from every earlier commit (#94); the archive of
  v0.0.1 on Zenodo still holds the email columns of `washdev.csv`.
  Addresses that authors wrote inside a statement are masked by the
  scraper and by the build, so no dataset and no review sheet holds one.
  Ten such addresses remain in review sheets of earlier commits. Phone
  and fax numbers left the raw snapshots and the datasets in version
  1.0.0 (#108); earlier commits and the releases up to 0.6.0 still hold
  them.
- **No credentials in the raw snapshots.** The scrapers drop access tokens
  from the URLs of a statement, replace a password stated in a statement by
  `[removed]`, and keep only the file path of the signed download links of
  supplementary files. The git history was not rewritten, so commits up to
  and including v0.4.0 still hold such values.

## Files

| File | Role | Maintained by |
|---|---|---|
| `build.R` | entry point of the build | code review |
| `data_processing.R` | the same entry under the file name the openwashdata review standard expects, with an overview of the processing steps | code review |
| `remove_contact_details.R` | removed phone and fax numbers from the raw snapshots; kept as the record of that change | code review |
| `check_reproducible.R` | compares a rebuild with the committed datasets | code review |
| `run_tests.R`, `tests/` | tests of the pipeline code | code review |
| `build_pages.R` | builds `README.md` and the site home `index.md` from `README.qmd`, `index.qmd` and `man/fragments/`, with the charts and the BibTeX file | with each release |
| `removed-keys.csv` | articles deliberately removed from a dataset, with the reason | humans (curation) |
| `pipeline/` | build, shared and writer functions of the pipeline | code review |
| `helpers.R` | shared helpers (strict CSV reader, country lookup and cleaning, email masking) | code review |
| `update_sources.R` | entry point of the monthly acquisition | code review |
| `monthly-data-update.md` | checklist of the monthly data update; a workflow opens it as an issue on the 5th of each month | code review |
| `update-log.csv` | what each acquisition run added, one row per journal and run | `update_sources.R` |
| `iwa_scraping.R`, `scrape_plan.R` | scraper of the four IWA journals, and the tested functions that decide what a run fetches | code review |
| `washdev.csv`, `ws.csv`, `jwh.csv`, `aqua.csv` | raw snapshots of the iwaponline.com scrapes | scrapers |
| `*_issues.csv` | cached list of journal issues per IWA journal | scrapers |
| `ploswater.csv` | raw snapshot of the PLOS Water download | `ploswater.R` |
| `private/` | signed supplement links and other files that are not committed | scrapers |
| `journalwash4d_cleaned.xlsx` | early manual collection for the washdev source, one row per article with its abstract; not referenced by any script, kept for provenance. The raw output it was cleaned from, `journalwash4d.xlsx`, was removed after version 0.6.0 and stays in the git history | frozen |
| `washdev-country-fixes.csv`, `washdev-supp-type-fixes.csv` | decision sheets keyed on `paperid` | humans (curation) |
| `washdev-record-fixes.csv` | decision sheet of the title and DOI of an article the scraper read wrongly, keyed on `paperid` | humans (curation) |
| `washdev-das-fixes.csv`, `ws-das-fixes.csv`, `jwh-das-fixes.csv`, `aqua-das-fixes.csv` | decision sheets of `das_type`, keyed on `paperid` | humans (curation) |
| `ploswater-das-fixes.csv` | decision sheet of `das_type`, keyed on `doi` | humans (curation) |
| `ploswater-code-scan.csv` | proposed `code_type`, `code_url` and `code_source` per article with the sentences behind them (#103) | `ploswater_fulltext.R` |
| `ploswater-code-fixes.csv` | decision sheet of `code_type`, keyed on `doi` | humans (curation) |
| `ploswater-accessible-data.csv` | link of the button "Accessible Data" per article page, with the time of the request (#99) | `ploswater_accessible_data.R` |
| `data-repositories.csv` | host list: which hosts, DOI prefixes and repository names count as a data repository | humans (curation) |
| `washdev-doi-backfill.csv`, `washdev-doi-review.csv` | Crossref DOI matches of `washdev` and the rows that did not match | frozen |
| `journal_wash_share.csv` | the measured 1996 to 2026 WASH share and the indexing decision per candidate journal (#18, `adr/0001`), written once on 2026-07-23 | frozen |
| `*-das-review.csv`, `*-country-review.csv` | review sheets | the build |
| `dictionary.csv` | data dictionary rendered in the README and pkgdown site | with each schema change |

The remaining scripts (`fair_scores.R`, `das_in_paper_*.R`, `suppfiles_*.R`,
`coverage-assessment/`, `platforms/`) are analyses that read the built datasets.
They are not part of the build pipeline.
