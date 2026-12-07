---
id: 2026-12-07-003-these-should-be-treated-the-same
timestamp: 2026-12-07T16:10:00+01:00
model: claude-fable-5-2
files_touched:
  - data-raw/ploswater-das-fixes.csv
  - data-raw/ws-das-fixes.csv
  - data-raw/aqua-das-fixes.csv
  - data-raw/jwh-das-fixes.csv
  - adr/0003-what-version-1-0-0-promises.md
  - data-raw/README.md
  - NEWS.md
---

these should be treated the same unless I documented the reason for why one is different than the other:

One thing stands out when they are read together. Rows 6, 7 and 8 follow the place online although part of the data is in the paper, while row 9 follows the paper although part is on Zenodo. And row 5 gives the repository level for deposited presentations, which are not the data of the study in the strict sense. These are your decisions and they stand; I name it because a reviewer of the paper could ask what the rule is when a statement names two places.
