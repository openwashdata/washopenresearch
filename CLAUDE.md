# washopenresearch

## Agent skills

Configured for the `to-spec`, `to-tickets` and `implement` skills.

### Issue tracker

Issues live in GitHub Issues at `openwashdata/washopenresearch` (via the
`gh` CLI).

### Triage labels

Only the `ready-for-agent` role is in use, under its default label name.

### Domain docs

Single-context: one `CONTEXT.md` at the repo root and ADRs in `adr/`.
`docs/` is the build folder of the package site and is not committed, so
nothing is kept there.

## README and site home

This package pilots a Quarto README and deviates from the standard
structure below in that point. The GitHub page and the home of the
package site are two pages written from one set of sources:

- `README.qmd` gives `README.md`, the short page GitHub shows.
- `index.qmd` gives `index.md`, the home of the package site, with the
  interactive chart and the variable tables. pkgdown takes `index.md`
  before `README.md`.
- Both include the text and the chart code in `man/fragments/`. Edit
  there, never in the two `.md` files.
- Build both with `Rscript data-raw/build_pages.R`, not with
  `devtools::build_readme()` alone. The run also writes the charts and
  `pkgdown/assets/washopenresearch.bib`.
- There is no `README.Rmd`, so `washr::update_citation()` does not
  maintain the DOI badge. The badge lines in `README.qmd` and
  `index.qmd` are kept by hand until washr supports the file.

# — pkgreview standards (from openwashdata/pkgreview) —

# openwashdata package standards

Standard version: 1.8.0 Organization profile: openwashdata Source:
<https://github.com/openwashdata/pkgreview>

This package was reviewed against the pkgreview standards recorded in
this file, applied with the openwashdata organization profile. It guides
every future Claude session working in this package, including sessions
by student contributors and external collaborators who have no review
tooling installed. Do not delete this file: it is the only record of
which standard version and organization profile this package was
reviewed against. The `/review-package` command writes it at review
start; the stamps above pin the standard and the org values for the
whole review.

Note: pkgdown renders every top-level `.md` file, so this file appears
on the package website as `CLAUDE.html`. That is accepted behavior (it
publicly records the standard the package was reviewed against); pkgdown
offers no configuration to exclude it. Do not delete the file to hide
it.

## Required floor and advisory tier

The standard has two tiers. Required items are the publication floor and
block publication: raw data preserved in `data-raw/` with a processing
script, the PII and sensitivity check done up front, a description of
the data, a dictionary with a description per variable, plus the
publication mechanics (CC BY 4.0 license, valid citation files,
`devtools::check()` passes, data loads, `.rda` in `data/` with CSV/XLSX
exports in `inst/extdata/`, the website deployed by the pkgdown
workflow). Advisory items are quality improvements (for example
tidyverse style in the processing script or NA coding); fix them when
practical, record the rest as optional follow-ups, and never let them
block publication.

## Rules a future session must not undo

- PII and sensitivity come first: no data is pushed anywhere public
  before the PII and sensitivity check has run over the column names and
  sampled values of every dataset. The check covers every revision in
  the git history, not only the current files: identifying data removed
  in an earlier commit stays recoverable from any clone, so a clean
  working tree is not enough. No direct identifiers (person names, phone
  numbers, email addresses, national or beneficiary IDs, household-level
  GPS coordinates) in any data file or in any historical revision.
  Household- or person-level data requires a named human sign-off on the
  review issue; an agent never certifies this on its own. Identifying
  data found in the history blocks publication until the history is
  cleaned.
- `data-raw/dictionary.csv` covers every variable in every dataset, each
  with a one-sentence plain-language description. The description is the
  most important field; it is written or confirmed by a human, never
  invented by an agent. The file keeps the five washr columns first
  (`directory`, `file_name`, `variable_name`, `variable_type`,
  `description`), further named columns such as `unit` after them, UTF-8
  without a byte order mark, one class name per `variable_type` value;
  the organization catalog parses it that way.
- Vignettes live in `vignettes/articles/`, never directly in
  `vignettes/`. This keeps pkgdown rendering correct and avoids CRAN
  issues.
- `_pkgdown.yml` follows the standard configuration below, including the
  analytics header, the navbar link to the organization’s website, the
  funding and community blocks of the sidebar and the footer that names
  the washr version and the publisher, all from the organization
  profile, and the brand wiring when the profile defines a brand. Do not
  remove or reorganize these blocks. `washr::update_website()` brings a
  file written by an older washr up to date and keeps the rest.
- The website is deployed by the pkgdown GitHub Actions workflow
  (`.github/workflows/pkgdown.yaml`) to the `gh-pages` branch on every
  push to `main`. `docs/` is ignored and never committed; a local
  [`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html)
  is a preview only.
- Analysis, validation, and testing scripts live in `analysis/` at the
  package root. They are intentionally outside `R/` and are not built
  into the installed package. Do not move or delete them; they exist for
  reproducibility.
- The license is CC BY 4.0. Do not change it.
- Missing values are coded as `NA`, never as empty strings, “NULL”,
  “N/A”, or sentinel numbers such as -99.
- Keywords and coverage live in DESCRIPTION, in `X-schema.org-keywords`
  (comma separated), `X-schema.org-spatialCoverage` (a place name), and
  `X-schema.org-temporalCoverage` (`YYYY-MM-DD/YYYY-MM-DD`).
  `washr::update_citation()` carries the keywords into CITATION.cff and
  `washr::update_metadata()` reads all three into the site metadata; do
  not type keywords into CITATION.cff by hand.
- After editing DESCRIPTION, run `washr::update_description()`.
- After version or author changes, run `washr::update_citation()` so
  DESCRIPTION, CITATION.cff, and inst/CITATION stay in sync. It keeps a
  DOI already on file and owns the DOI badge in README.Rmd; do not edit
  the badge by hand. washr 1.2.1 or newer is the floor for these calls.
- Raw data stays in `data-raw/`, processed `.rda` data in `data/`, and
  CSV/XLSX exports in `inst/extdata/`.

## Package structure

    package-name/
    ├── DESCRIPTION
    ├── NAMESPACE
    ├── R/package-name.R          # roxygen data documentation
    ├── data/package-name.rda     # single dataset: named after the package
    ├── data-raw/
    │   ├── data_processing.R
    │   └── dictionary.csv
    ├── inst/
    │   ├── CITATION
    │   └── extdata/              # CSV and XLSX exports
    ├── man/
    ├── vignettes/articles/       # all vignettes go here
    ├── analysis/                 # analysis scripts, not built
    ├── pkgdown/templates/in-header.html   # schema.org JSON-LD from washr::update_metadata(), Rbuildignored
    ├── _brand.yml                # only when the org profile defines a brand (washr::use_brand())
    ├── logos/                    # the brand's logo files, same condition
    ├── README.Rmd / README.md
    ├── NEWS.md
    ├── CITATION.cff
    ├── _pkgdown.yml
    ├── .gitignore                # ignores docs/ (the site is built in CI)
    └── .github/workflows/
        ├── R-CMD-check.yaml      # washr::setup_ci(); triggers include dev
        └── pkgdown.yaml          # builds and deploys the site to gh-pages

Multi-dataset packages: one `.rda` in `data/` and one roxygen `.R` file
per dataset, each with a unique, descriptive name; no dataset is named
after the package. The `_pkgdown.yml` reference index lists every
dataset.

## Standard \_pkgdown.yml

Replace `packagename` with the actual package name. `url` is the site
base URL (canonical links, sitemap.xml, redirects), so it must be the
Pages URL, never the GitHub repo URL; the repo link lives in
`home.links`. The commented `bslib` and `opengraph` lines are written by
`washr::use_brand()` when the organization profile defines a brand;
leave them out otherwise. The navbar link, the community block and the
publisher sentence carry the openwashdata values; a package of another
organization takes its profile’s `home_url`, `community_text` and
`publisher_text`, and leaves a block out when the profile says `none`.
The washr line names the version recorded in `Config/washr/version` of
DESCRIPTION.

``` yaml
url: https://openwashdata.github.io/packagename/
template:
  bootstrap: 5
  # bslib:
  #   brand: _brand.yml
  # opengraph:
  #   image:
  #     src: https://raw.githubusercontent.com/openwashdata/brand/vX.Y.Z/assets/social-preview.png
  #     alt: openwashdata, social preview image
  includes:
    in_header: |
      <script defer data-domain="openwashdata.github.io" src="https://plausible.io/js/script.js"></script>

navbar:
  structure:
    right: [search, home, github, lightswitch]
  components:
    home:
      text: openwashdata.org
      href: https://openwashdata.org
      aria-label: openwashdata website

home:
  links:
    - icon: github
      text: GitHub repository
      href: https://github.com/openwashdata/packagename
  sidebar:
    structure: [links, citation, authors, dev, custom, community]
    components:
      custom:
        title: Funding
        text: This project was funded by the [Open Research Data Program of the ETH Board](https://ethrat.ch/en/eth-domain/open-research-data/).
      community:
        title: openwashdata
        text: This package is part of [openwashdata](https://openwashdata.org). Browse the [data catalogue](https://openwashdata.org/pages/gallery/data/) or get the [newsletter](https://openwashdata.org/pages/newsletter/).

authors:
  footer:
    roles: [cre, fnd]
    text: "Crafted by"
  sidebar:
    roles: [cre, aut, ctb]
    before: "So *who* does the work?"
    after: "Thanks all!"

footer:
  structure:
    left: [developed_by, publisher]
    right: [washr, built_with]
  components:
    publisher: Published by [openwashdata](https://openwashdata.org), a project of [Global Health Engineering](https://ghe.ethz.ch/) at ETH Zurich.
    washr: Package built with [washr](https://openwashdata.github.io/washr/) 1.2.1.

reference:
- title: "Data"
  desc: "Access the packagename dataset"
  contents:
  - packagename
```

Multi-dataset packages: list one entry per data object under `contents`,
each with its unique, descriptive name; none of them is named after the
package.

## Code style

- 2 spaces for indentation, no tabs; maximum 80 characters per line
- tidyverse style for R code; snake_case for functions and variables

## Useful commands

- Rebuild README: `R -e "devtools::build_readme()"`
- Rebuild documentation: `R -e "devtools::document()"`
- Full check: `R -e "devtools::check()"`
- Refresh the site metadata after DESCRIPTION, dictionary, or citation
  changes: `R -e "washr::update_metadata()"`
- Bring `_pkgdown.yml` up to date after a washr release:
  `R -e "washr::update_website()"`
- Preview the website locally: `R -e "pkgdown::build_site()"` (writes
  the ignored `docs/`; the published site is built by the pkgdown
  workflow on the next push to `main`)
