---
status: accepted
date: 2026-12-06
---

# From version 1.0.0 on the columns and the six statement type levels are fixed

Context: up to version 0.6.0 the package changed its datasets, their columns and the levels of `das_type` from one version to the next. Version 1.0.0 holds five whole-journal datasets (`washdev`, `ws`, `jwh`, `aqua`, `ploswater`) with one set of six levels of `das_type` in every dataset. A user who builds on the package needs to know what stays the same from here on. This record says what version 1.0.0 promises and what it leaves open.

## Decision

- **The columns are fixed.** From 1.0.0 on, each of the five datasets keeps its columns as `data-raw/dictionary.csv` lists them: their names, their types and their meaning. The four IWA datasets have 28 columns and `ploswater` has 33.
- **The six statement type levels are fixed.** `das_type` is a factor with the levels "in paper", "on request", "available in online repository", "available online outside a repository", "not shareable" and "no data generated", in this order, in every dataset. A statement that fits none of them has a missing `das_type`, and its text is in `das`.
- **"available in online repository" means a deposit by the authors.** The authors deposited the data of the study in a data repository. "available online outside a repository" covers the authors' own data outside a data repository (GitHub or a similar platform alone, a file sharing link) and public third party sources the authors did not deposit to (portals of governments, agencies and survey programmes). `data-raw/data-repositories.csv` lists the hosts, DOI prefixes and repository names that count as a data repository.
- **The most open place decides.** A statement that places data of the study in more than one place has the level of the most open one, in this order: "available in online repository", "available online outside a repository", "in paper", "on request", "not shareable". A place counts when the statement says that data of the study are there. Code, model files, presentations, the contact page of a review board and a form for access do not count.
- **A marker for statements that could not be retrieved may come later.** It would come as a new column. The existing columns and the six levels would stay as they are.
- **New sources arrive as new datasets.** A new journal, or the article-level dataset of record 0001, is added as a dataset of its own. It never changes an existing dataset.
- **The datasets `uncnewsletter` and `datapapers` are not part of 1.0.0.** They were removed before this version. Version 0.6.0 is the last version that holds them: <https://github.com/openwashdata/washopenresearch/releases/tag/v0.6.0>.
- **Access to the four IWA journals is a named open item and does not block 1.0.0.** iwaponline.com refuses the client since it identifies itself (#78, record 0002). Until access is settled, `washdev`, `ws`, `jwh` and `aqua` hold the journal issues of version 0.5.0.
- **A new column is a minor version, and a change of the schema is a major version.** A new column is a minor version, while a column that is renamed, removed or given another type, or a change to the six levels, is a major version (2.0.0).

## Consequences

- A monthly data update adds rows and leaves the schema alone. It stays a minor version, as `data-raw/monthly-data-update.md` says.
- The validation gate already stops a build that breaks two of these promises: a dataset whose columns differ from `data-raw/dictionary.csv`, and a `das_type` that is not a factor with exactly the six levels.
- A decision on a single statement in a sheet `data-raw/<dataset>-das-fixes.csv` changes a value of `das_type` and no level. It is not a change of the schema. This holds for the reserved sheet value `none` as well: it sets the `das_type` of one article to missing where a rule gives a level and the statement fits none. `none` is a value of the sheets only and never a level of `das_type`.
- A changed verdict on a host in `data-raw/data-repositories.csv` is the same kind of change. It moves statements between two existing levels and changes no level.
- When access to the IWA journals is settled, the four datasets gain the issues published since version 0.5.0 in a data update. Nothing in this record has to change for that.
- Refs #78, records 0001 and 0002.
