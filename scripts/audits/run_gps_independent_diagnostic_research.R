#!/usr/bin/env Rscript

arguments <- commandArgs(trailingOnly = TRUE)
if (length(arguments) != 4L) {
  stop(
    "Usage: run_gps_independent_diagnostic_research.R <stage2c-evidence> <supplementary-evidence> <accepted-g3b2a-package> <output-directory>",
    call. = FALSE
  )
}

repository_root <- normalizePath(getwd(), winslash = "/", mustWork = TRUE)
repository_revision <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)
source(file.path(repository_root, "R", "quality", "gps_measurement_foundation.R"))
source(file.path(repository_root, "R", "quality", "profile_activity_track_integrity.R"))
source(file.path(repository_root, "R", "quality", "gps_independent_diagnostics.R"))
source(file.path(repository_root, "R", "quality", "reconcile_gps_stage2ca_scientific_evidence.R"))
source(file.path(repository_root, "R", "quality", "evaluate_gps_independent_diagnostics.R"))

result <- write_gps_g3b3b_research_package(
  normalizePath(path.expand(arguments[[1L]]), mustWork = TRUE),
  normalizePath(path.expand(arguments[[2L]]), mustWork = TRUE),
  normalizePath(path.expand(arguments[[3L]]), mustWork = TRUE),
  path.expand(arguments[[4L]]), repository_root, repository_revision
)
message(
  "G3B.3B research package: ", result$output_directory,
  " (", length(result$cases), " cases, ", nrow(result$findings), " findings)"
)
