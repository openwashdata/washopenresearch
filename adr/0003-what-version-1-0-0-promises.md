---
status: proposed
date: 2026-12-03
---

# From version 1.0.0 on the columns and the five statement type levels are fixed

Context: up to version 0.6.0 the package changed its datasets, their columns and the levels of `das_type` from one version to the next. Version 1.0.0 holds five whole-journal datasets (`washdev`, `ws`, `jwh`, `aqua`, `ploswater`) with one set of five levels of `das_type` in every dataset. A user who builds on the package needs to know what stays the same from here on. This record says what version 1.0.0 promises and what it leaves open.

## Decision

- **The columns are fixed.** From 1.0.0 on, each of the five datasets keeps its columns as `data-raw/dictionary.csv` lists them: their names, their types and their meaning. The four IWA datasets have 27 columns and `ploswater` has 30.
- **The five statement type levels are fixed.** `das_type` is a factor with the levels "available in online repository", "in paper", "on request", "not shareable" and "no data generated", in this order, in every dataset. A statement that fits none of them has a missing `das_type`, and its text is in `das`.
- **A marker for statements that could not be retrieved may come later.** It would come as a new column. The existing columns and the five levels would stay as they are.
- **New sources arrive as new datasets.** A new journal, or the article-level dataset of record 0001, is added as a dataset of its own. It never changes an existing dataset.
- **The datasets `uncnewsletter` and `datapapers` are not part of 1.0.0.** They were removed before this version. Version 0.6.0 is the last version that holds them: <https://github.com/openwashdata/washopenresearch/releases/tag/v0.6.0>.
- **Access to the four IWA journals is a named open item and does not block 1.0.0.** iwaponline.com refuses the client since it identifies itself (#78, record 0002). Until access is settled, `washdev`, `ws`, `jwh` and `aqua` hold the journal issues of version 0.5.0.
- **A change of the schema is a major version.** A column that is renamed, removed or given another type, or a change to the five levels, would be version 2.0.0.

## Consequences

- A monthly data update adds rows and leaves the schema alone. It stays a minor version, as `data-raw/monthly-data-update.md` says.
- The validation gate already stops a build that breaks two of these promises: a dataset whose columns differ from `data-raw/dictionary.csv`, and a `das_type` that is not a factor with exactly the five levels.
- A decision on a single statement in a sheet `data-raw/<dataset>-das-fixes.csv` changes a value of `das_type` and no level. It is not a change of the schema.
- When access to the IWA journals is settled, the four datasets gain the issues published since version 0.5.0 in a data update. Nothing in this record has to change for that.
- Refs #78, records 0001 and 0002.
