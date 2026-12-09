The monthly data update: fetch what the journals published since the last release, rebuild the datasets and publish a new version. `data-raw/README.md` describes every step.

## Fetch and build

- [ ] `git switch dev && git pull`
- [ ] Fetch the release tags, which the build compares against: `git fetch origin --tags --force`
- [ ] Restore the pinned packages if `renv.lock` changed, or if `Rscript -e 'renv::load(); renv::status()'` reports packages that are not installed (a new clone, a moved clone, a new R version): `Rscript -e 'renv::load(); renv::restore()'`
- [ ] Fetch what is new, with the machine kept awake: `caffeinate -i Rscript data-raw/update_sources.R ploswater`. The four IWA journals are on hold (see "IWA journals on hold" in `data-raw/README.md`). Do not run the command without a source name until that section says otherwise
- [ ] Read the last rows of `data-raw/update-log.csv`. Run the command again for every journal with `finished` = `FALSE`, at most twice. If a site refuses the client, stop and do not retry
- [ ] The command above runs three steps for `ploswater`: the fetch, which keeps the XML of every new article under `data-raw/ploswater-xml/` (not in git); the "Accessible Data" link of the new article pages (`data-raw/ploswater_accessible_data.R`, one page every 30 seconds); and the scan of the kept full text for supplementary files and shared code (`data-raw/ploswater_fulltext.R`, no requests). Each step can be run again by itself. The build stops while an article has no row in `data-raw/ploswater-accessible-data.csv` or `data-raw/ploswater-code-scan.csv`
- [ ] Read the diff of `data-raw/ploswater-code-scan.csv`. Check the proposed `code_type` of every new article that has one, and of every new article with a value in `code_host_links` and "nothing stated". To change a value, add a row to `data-raw/ploswater-code-fixes.csv` and rebuild
- [ ] Rebuild the datasets: `Rscript data-raw/build.R`
- [ ] Read the diff of the review sheets (`data-raw/*-das-review.csv`, `data-raw/*-country-review.csv`). To act on a row, add it to a decision sheet and rebuild. "Sheets" in `data-raw/README.md` lists the decision sheet of each dataset

## Release

- [ ] Bump the minor version and set the date in `DESCRIPTION`, and the version in `inst/CITATION`
- [ ] Set the end of the temporal coverage in `DESCRIPTION` to the newest publication date in `ploswater`, and refresh the site metadata: `Rscript -e 'load("data/ploswater.rda"); desc::desc_set("X-schema.org-temporalCoverage", paste0("1998-01-01/", max(ploswater$publication_date)))'`, then `washr::update_metadata()`
- [ ] Regenerate the documentation, the README and the site home: `devtools::document()`, `Rscript data-raw/build_pages.R` (it builds `README.md` and `index.md` and writes the charts and the BibTeX file)
- [ ] Write the changelog entry in `NEWS.md`, with the coverage table from the new README and the rows this run added from `data-raw/update-log.csv`
- [ ] Regenerate the citation metadata: `washr::update_zenodo_json()`, `cffr::cff_write()`
- [ ] Put the package name back in front of the title in `.zenodo.json`, which the step above writes without it: the line reads `"title": "washopenresearch: Data and code sharing practices in WASH research journals",`. The step goes when washr writes the title this way (https://github.com/openwashdata/washr/issues/182)
- [ ] Optional preview of the package site: `pkgdown::build_site()`. `docs/` is not committed, and the pkgdown workflow builds and deploys the site after the merge
- [ ] Run the tests of the pipeline code and the package check: `Rscript data-raw/run_tests.R`, `devtools::check()`
- [ ] Commit, then confirm that the committed data follows from the committed inputs: `Rscript data-raw/check_reproducible.R`
- [ ] Push `dev` and open the pull request from `dev` into `main`. Both workflows are green
- [ ] Merge, tag the version and publish the GitHub release
- [ ] Confirm that the new version is on Zenodo under [10.5281/zenodo.11185699](https://doi.org/10.5281/zenodo.11185699)
- [ ] Sync dev with main and push origin/dev
