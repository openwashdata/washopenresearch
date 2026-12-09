# Build pipeline for the package datasets (see data-raw/README.md).
#
# Inputs are the committed raw snapshots and sheets in data-raw/.
# Acquisition (scraping) is not part of this pipeline.

# The pipeline must run against the pinned packages, and by the time this
# file is read it is too late to switch libraries. Entry scripts call
# renv::load() first, for example: Rscript data-raw/build.R
if (!nzchar(Sys.getenv("RENV_PROJECT"))) {
  stop(
    "The pinned environment is not loaded. Run the pipeline through an ",
    "entry script, or call renv::load() before targets::tar_make().",
    call. = FALSE
  )
}

library(targets)

# Only the shared helpers and the pipeline functions. Sourcing all of
# data-raw/ would execute the scrapers and the analysis scripts.
tar_source(c("data-raw/helpers.R", "data-raw/pipeline"))

datasets <- c("washdev", "ws", "jwh", "aqua", "ploswater")
iwa_journals <- c("washdev", "ws", "jwh", "aqua")

# The two targets of a dataset: <dataset>_built holds what the build
# function returns, and <dataset> is that object once it has passed the
# validation gate. Everything downstream uses the validated one.
#
# The build also depends on renv.lock: the pipeline store cannot see a
# changed package version, and another version of readr or countries can
# change a dataset.
dataset_target <- function(name, command) {
  built <- paste0(name, "_built")
  list(
    tar_target_raw(built, bquote({
      renv_lock_file
      .(substitute(command))
    })),
    tar_target_raw(name, bquote(
      validate_dataset(.(as.symbol(built)), .(name), dictionary_file, removed_keys_file)
    ))
  )
}

# One writer target per dataset, named <dataset>_files: the package data
# file and the CSV and XLSX exports.
dataset_files <- lapply(datasets, function(name) {
  tar_target_raw(
    paste0(name, "_files"),
    bquote(write_dataset(.(as.symbol(name)), .(name))),
    format = "file"
  )
})

# The review sheets of each IWA journal, named <journal>_review_files.
iwa_review_files <- lapply(iwa_journals, function(name) {
  tar_target_raw(
    paste0(name, "_review_files"),
    bquote(write_iwa_review_sheets(
      .(as.symbol(name)), .(name), .(as.symbol(paste0(name, "_das_fixes_file")))
    )),
    format = "file"
  )
})

list(
  tar_target(renv_lock_file, "renv.lock", format = "file"),

  # Raw snapshots ------------------------------------------------------------
  tar_target(washdev_raw_file, "data-raw/washdev.csv", format = "file"),
  tar_target(ws_raw_file, "data-raw/ws.csv", format = "file"),
  tar_target(jwh_raw_file, "data-raw/jwh.csv", format = "file"),
  tar_target(aqua_raw_file, "data-raw/aqua.csv", format = "file"),
  tar_target(ploswater_raw_file, "data-raw/ploswater.csv", format = "file"),
  tar_target(
    ploswater_accessible_data_file, "data-raw/ploswater-accessible-data.csv",
    format = "file"
  ),
  tar_target(
    ploswater_code_scan_file, "data-raw/ploswater-code-scan.csv",
    format = "file"
  ),
  tar_target(
    ploswater_code_fixes_file, "data-raw/ploswater-code-fixes.csv",
    format = "file"
  ),

  # Inputs of the validation gate --------------------------------------------
  tar_target(dictionary_file, "data-raw/dictionary.csv", format = "file"),
  tar_target(removed_keys_file, "data-raw/removed-keys.csv", format = "file"),

  # The host list -----------------------------------------------------------
  # Which hosts, DOI prefixes and repository names count as a data
  # repository. It splits "available in online repository" from "available
  # online outside a repository" in every dataset.
  tar_target(
    data_repositories_file, "data-raw/data-repositories.csv",
    format = "file"
  ),

  # Decision sheets ----------------------------------------------------------
  tar_target(
    washdev_country_fixes_file, "data-raw/washdev-country-fixes.csv",
    format = "file"
  ),
  tar_target(
    washdev_supp_type_fixes_file, "data-raw/washdev-supp-type-fixes.csv",
    format = "file"
  ),
  # Corrections of the record of an article the scraper read wrongly.
  tar_target(
    washdev_record_fixes_file, "data-raw/washdev-record-fixes.csv",
    format = "file"
  ),
  # One das_type decision sheet per dataset.
  tar_target(
    washdev_das_fixes_file, "data-raw/washdev-das-fixes.csv",
    format = "file"
  ),
  tar_target(ws_das_fixes_file, "data-raw/ws-das-fixes.csv", format = "file"),
  tar_target(jwh_das_fixes_file, "data-raw/jwh-das-fixes.csv", format = "file"),
  tar_target(aqua_das_fixes_file, "data-raw/aqua-das-fixes.csv", format = "file"),
  tar_target(
    ploswater_das_fixes_file, "data-raw/ploswater-das-fixes.csv",
    format = "file"
  ),

  # Frozen input -------------------------------------------------------------
  # Written once by data-raw/backfill_dois.R; not regenerated.
  tar_target(
    washdev_doi_backfill_file, "data-raw/washdev-doi-backfill.csv",
    format = "file"
  ),

  # Datasets -----------------------------------------------------------------
  dataset_target(
    "washdev",
    build_iwa(
      washdev_raw_file, iwa_config("washdev"), data_repositories_file,
      country_fixes_file = washdev_country_fixes_file,
      supp_type_fixes_file = washdev_supp_type_fixes_file,
      doi_backfill_file = washdev_doi_backfill_file,
      das_fixes_file = washdev_das_fixes_file,
      record_fixes_file = washdev_record_fixes_file,
      removed_keys_file = removed_keys_file,
      dataset = "washdev"
    )
  ),
  dataset_target(
    "ws",
    build_iwa(
      ws_raw_file, iwa_config("ws"), data_repositories_file,
      das_fixes_file = ws_das_fixes_file,
      removed_keys_file = removed_keys_file,
      dataset = "ws"
    )
  ),
  dataset_target(
    "jwh",
    build_iwa(
      jwh_raw_file, iwa_config("jwh"), data_repositories_file,
      das_fixes_file = jwh_das_fixes_file,
      removed_keys_file = removed_keys_file,
      dataset = "jwh"
    )
  ),
  dataset_target(
    "aqua",
    build_iwa(
      aqua_raw_file, iwa_config("aqua"), data_repositories_file,
      das_fixes_file = aqua_das_fixes_file,
      removed_keys_file = removed_keys_file,
      dataset = "aqua"
    )
  ),
  dataset_target(
    "ploswater",
    build_ploswater(
      ploswater_raw_file,
      das_fixes_file = ploswater_das_fixes_file,
      repositories_file = data_repositories_file,
      accessible_data_file = ploswater_accessible_data_file,
      code_scan_file = ploswater_code_scan_file,
      code_fixes_file = ploswater_code_fixes_file
    )
  ),

  # Committed outputs --------------------------------------------------------
  dataset_files,
  iwa_review_files,
  tar_target(
    ploswater_review_files,
    write_ploswater_review_sheets(ploswater, ploswater_das_fixes_file),
    format = "file"
  )
)
