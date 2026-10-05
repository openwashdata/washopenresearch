# JeSLIB Data in Action paper

This folder holds the work on the data paper about washopenresearch for the Journal of eScience Librarianship (JeSLIB), article type Data in Action (issue #54). It lives on the branch `paper/jeslib` and is left out of the package build.

The paper is written in three versions:

- `drafts/v1.qmd` and `drafts/v2.qmd` are two independent drafts written by AI agents from the same brief and sources. Neither agent saw the other draft.
- `vignettes/articles/jeslib-data-paper.qmd` is the third version, written by Lars Schöbitz from the two drafts, the co-authors' review comments and `brief.md`. It becomes an article on the package website at submission.

Each version is tagged in git (`paper-v1`, `paper-v2`, `paper-v3`).

## Files

| File | Purpose |
|---|---|
| `brief.md` | Lars's written answers per template section, the input for every version |
| `skeleton.qmd` | The template's headings and rules; every version starts from a copy |
| `_common.R` | Loads the datasets from `data/` and computes every number and Table 1 |
| `version-dois.csv` | Zenodo version DOI per package version, filled when a release is archived |
| `render.R` | Renders a version to Word and HTML and checks the journal's limits |
| `wordcount.lua` | Pandoc filter behind the checks in `render.R` |
| `jeslib-template.docx` | The journal's Data in Action template (Version 1, 2024-03-12), used for the Word styles |
| `chicago-author-date-17th-edition.csl` | Citation style the journal asks for |
| `references.bib` | Export of the Zotero collection man-data-washopenresearch |
| `reviews/` | Co-authors' commented Word files and a summary of their comments |

## Render a version

```sh
Rscript paper/render.R paper/drafts/v1.qmd
```

This writes `paper/out/v1.docx` and `paper/out/v1.html` and reports the word counts against the limits (1,000 words of main text, 250 words of abstract), the number of tables and figures (only Table 1 is allowed), and whether the title contains "data" or "dataset". Quarto is taken from `QUARTO_PATH`, the shell path or the copy bundled with RStudio. When Zotero is running, `references.bib` is refreshed from the collection first.

Every number in the text comes from inline R using `_common.R`. A render therefore always describes the data of the commit it runs on. Before submission the branch takes in the release that the paper describes, and `version-dois.csv` gets that release's Zenodo DOI.
