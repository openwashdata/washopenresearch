# Shared setup for every version of the JeSLIB Data in Action paper
# (paper/drafts/v1.qmd, paper/drafts/v2.qmd and
# vignettes/articles/jeslib-data-paper.qmd). Every number and Table 1 in the
# text come from here, so the paper always describes the data of the commit
# it is rendered from.

root <- rprojroot::find_package_root_file()

# The datasets are read from data/ of this checkout, not from an installed
# copy of the package, so that a render cannot describe another version.
load_dataset <- function(name) {
  env <- new.env()
  load(file.path(root, "data", paste0(name, ".rda")), envir = env)
  get(name, envir = env)
}

# The five datasets of version 1.0.0.
dataset_names <- c("washdev", "ws", "jwh", "aqua", "ploswater")
datasets <- setNames(lapply(dataset_names, load_dataset), dataset_names)

# Version of the package this checkout holds, and the DOIs to cite.
paper_version <- read.dcf(file.path(root, "DESCRIPTION"), fields = "Version")[[1]]
concept_doi <- "10.5281/zenodo.11185699"

# Version DOIs are added to paper/version-dois.csv when a release is archived
# on Zenodo. Until the described version has one, the concept DOI stands in
# and version_doi_pending is TRUE, which render.R reports.
version_dois <- utils::read.csv(file.path(root, "paper", "version-dois.csv"), colClasses = "character")
version_doi <- version_dois$doi[version_dois$version == paper_version]
version_doi_pending <- length(version_doi) == 0
if (version_doi_pending) version_doi <- concept_doi

doi_url <- function(doi) paste0("https://doi.org/", doi)

# Datasets that are updated with every release, and those that are frozen.
monthly <- c("washdev", "ws", "jwh", "aqua", "ploswater")
frozen <- c("uncnewsletter", "datapapers")

journal_names <- c(
  washdev = "Journal of Water, Sanitation and Hygiene for Development",
  ws = "Water Supply",
  jwh = "Journal of Water and Health",
  aqua = "AQUA - Water Infrastructure, Ecosystems and Society",
  ploswater = "PLOS Water",
  uncnewsletter = "North Carolina Water News (research section)",
  datapapers = "Data papers in seven data journals"
)

# The newest journal issue in a dataset, by volume and issue number (the same
# rule as the coverage table in README.Rmd).
latest_issue <- function(data) {
  newest <- data[data$volume == max(data$volume), ]
  number <- suppressWarnings(as.integer(sub("-.*", "", as.character(newest$issue))))
  paste0("Vol. ", max(data$volume), " Issue ", newest$issue[which.max(number)])
}

# Descriptive counts per dataset. Counts only, no analysis: a Data in Action
# article describes the data and does not report results.
coverage <- do.call(rbind, lapply(dataset_names, function(name) {
  data <- datasets[[name]]
  data.frame(
    dataset = name,
    source = journal_names[[name]],
    updates = if (name %in% monthly) "monthly" else "frozen",
    articles = nrow(data),
    first_year = min(data$published_year, na.rm = TRUE),
    last_year = max(data$published_year, na.rm = TRUE),
    row.names = NULL
  )
}))

n_articles <- sum(coverage$articles)
n_datasets <- length(dataset_names)
n_monthly <- length(monthly)
first_year <- min(coverage$first_year)
last_year <- max(coverage$last_year)
fmt <- function(x) format(x, big.mark = ",")

# Table 1 of the template: every file or dataset the article describes, with
# its file types and the repository identifier. All files sit in the one
# Zenodo archive of the release, so they share its DOI.
table1 <- rbind(
  data.frame(
    Label = paste("Dataset", seq_along(dataset_names)),
    Name = paste0(dataset_names, " (", unname(journal_names[dataset_names]), ")"),
    `File types` = "R data (.rda), CSV (.csv), Excel (.xlsx)",
    check.names = FALSE
  ),
  data.frame(
    Label = paste("Data file", 1:3),
    Name = c("Data dictionary (data-raw/dictionary.csv)", "README (README.md)", "R package source code and build pipeline"),
    `File types` = c("CSV (.csv)", "Markdown (.md)", "R scripts (.R), R package"),
    check.names = FALSE
  )
)
table1$`Data repository and identifier` <- paste("Zenodo", doi_url(version_doi))
# Column headings as the template words them
names(table1) <- c("Label", "Name of data file/data set", "File types (file extension)",
                   "Data repository and identifier (DOI or accession number)")
