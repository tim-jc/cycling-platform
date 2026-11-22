evaluation_path <- function(...) {
  path <- file.path(...)
  if (!file.exists(path)) path <- file.path("..", "..", path)
  path
}

source(evaluation_path("R", "quality", "gps_measurement_foundation.R"))
source(evaluation_path("R", "quality", "profile_activity_track_integrity.R"))
source(evaluation_path("R", "quality", "gps_independent_diagnostics.R"))
source(evaluation_path("R", "quality", "evaluate_gps_independent_diagnostics.R"))

evaluation_case <- function(request_id, longitude, time = seq_along(longitude), distance = seq_along(longitude) * 10) {
  observations <- data.frame(
    activity_id = "123", sample_index = seq_along(longitude),
    latitude = rep(51, length(longitude)), longitude = longitude,
    time_seconds = time, distance_metres = distance,
    stringsAsFactors = FALSE
  )
  list(request_id = request_id, observations = observations, measured = measure_gps_track(observations))
}

testthat::test_that("calibration evaluation preserves case identity and family states", {
  cases <- list(
    evaluation_case("ORDINARY", c(0, 0.0001, 0.0002, 0.0003)),
    evaluation_case("GAP", c(0, 0.001, 0.002, 0.003), time = c(0, 1, 600, 601))
  )
  findings <- gps_diagnostic_bind(lapply(cases, gps_g3b3b_evaluate_case))
  testthat::expect_setequal(unique(findings$request_id), c("ORDINARY", "GAP"))
  testthat::expect_true(all(findings$research_version == GPS_G3B3B_RESEARCH_VERSION))
  matrix <- gps_g3b3b_case_matrix(findings)
  testthat::expect_equal(sum(matrix$finding_count), nrow(findings))
  testthat::expect_false(any(grepl("ACCEPTED|REJECTED|UNCERTAIN", unlist(findings))))
})

testthat::test_that("parameter sensitivity reports counts without selecting a threshold", {
  cases <- list(evaluation_case("SENSITIVITY", c(0, 0.001, 0.002, 0.003)))
  result <- gps_g3b3b_sensitivity(cases)
  testthat::expect_setequal(unique(result$diagnostic_family), c(
    "A_SPATIOTEMPORAL", "B_REPETITION", "C_SPEED", "D_DIRECTION", "E_DISTANCE_CONSISTENCY"
  ))
  testthat::expect_true(all(grepl("not prevalence", result$interpretation)))
  testthat::expect_true(length(unique(result$variant)) >= 15L)
})

testthat::test_that("visual research devices close cleanly", {
  cases <- list(
    evaluation_case("STAGE2C_STANDARD_START_DUPLICATES_X", c(0, 0, 0, 0.001)),
    evaluation_case("STAGE2C_EPISODE_X_KINGSTON", c(0, 0.001, 0.002, 0.003))
  )
  directory <- tempfile("gps-diagnostic-visuals-")
  dir.create(directory)
  paths <- file.path(directory, paste0(c("a", "b", "c", "d"), ".svg"))
  before <- grDevices::dev.cur()
  gps_g3b3b_visuals(cases, paths)
  testthat::expect_true(all(file.exists(paths)))
  testthat::expect_true(all(file.info(paths)$size > 0))
  testthat::expect_equal(grDevices::dev.cur(), before)
  testthat::expect_false(file.exists("Rplots.pdf"))
})

testthat::test_that("research output destination refuses collisions before writing", {
  directory <- tempfile("gps-diagnostic-output-")
  dir.create(directory)
  writeLines("protected", file.path(directory, "research_summary.md"))
  testthat::expect_error(
    validate_track_evidence_output_destination(
      directory, c("diagnostic_findings.csv", "research_summary.md"),
      repository_root = normalizePath(".", mustWork = TRUE)
    ),
    "Refusing to overwrite"
  )
  testthat::expect_false(file.exists(file.path(directory, "diagnostic_findings.csv")))
  testthat::expect_equal(readLines(file.path(directory, "research_summary.md")), "protected")
})

testthat::test_that("counterexamples include every diagnostic family", {
  result <- gps_g3b3b_counterexamples()
  testthat::expect_setequal(unique(result$diagnostic_family), c(
    "A_SPATIOTEMPORAL", "B_REPETITION", "C_SPEED", "D_DIRECTION", "E_DISTANCE_CONSISTENCY"
  ))
  testthat::expect_true(all(nzchar(result$limitation_demonstrated)))
})
