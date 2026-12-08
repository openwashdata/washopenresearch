# Data processing of washopenresearch: from the raw snapshots in data-raw/
# to the datasets in data/ and the exports in inst/extdata/.
#
# Run from the package root:
#   Rscript data-raw/data_processing.R
#
# The processing is a targets pipeline, defined in _targets.R, and this file
# is its entry. It does the same as data-raw/build.R, which the workflows
# and data-raw/README.md name. The steps, each in its own file:
#
#   data-raw/helpers.R                 shared cleaning functions
#   data-raw/pipeline/build_iwa.R      the four IWA datasets: washdev, ws,
#                                      jwh, aqua
#   data-raw/pipeline/build_ploswater.R  the ploswater dataset
#   data-raw/pipeline/shared.R         steps both builds use
#   data-raw/pipeline/validate.R       the validation gate every dataset
#                                      passes before it is written
#   data-raw/pipeline/write_outputs.R  writes data/*.rda and the CSV and
#                                      XLSX exports in inst/extdata/
#
# Inputs are the raw snapshots data-raw/<dataset>.csv and the decision
# sheets beside them. Every manual correction is a row in a sheet, never an
# edit of a dataset. Collecting the raw snapshots from the journal websites
# is not part of the processing; data-raw/README.md describes it.

renv::load(quiet = TRUE)

targets::tar_make()
