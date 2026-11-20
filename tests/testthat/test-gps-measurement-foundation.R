measurement_path <- function(...) {
  path <- file.path(...)
  if (!file.exists(path)) path <- file.path("..", "..", path)
  path
}

source(measurement_path("R", "quality", "gps_measurement_foundation.R"))
source(measurement_path("R", "quality", "verify_gps_measurement_reproduction.R"))

measurement_fixture <- function(
  latitude = c(0, 0, 0), longitude = c(0, 0.001, 0.002),
  time_seconds = c(0, 10, 20), distance_metres = c(0, 100, 200),
  sample_index = seq_along(latitude), activity_id = "9007199254740993"
) {
  data.frame(
    activity_id = rep(activity_id, length(latitude)), sample_index = sample_index,
    latitude = latitude, longitude = longitude, time_seconds = time_seconds,
    distance_metres = distance_metres, stringsAsFactors = FALSE
  )
}

testthat::test_that("ordinary measurements are aligned, deterministic, and precise", {
  samples <- measurement_fixture()
  first <- measure_gps_track(samples)
  second <- measure_gps_track(samples)
  testthat::expect_identical(first, second)
  testthat::expect_identical(first$observations$activity_id, rep("9007199254740993", 3L))
  testthat::expect_equal(first$segments$source_row_from, 1:2)
  testthat::expect_equal(first$segments$source_row_to, 2:3)
  expected <- 6371008.8 * pi / 180 * 0.001
  testthat::expect_equal(first$segments$geographic_displacement_metres, rep(expected, 2), tolerance = 1e-9)
  testthat::expect_equal(first$segments$implied_geographic_speed_metres_per_second, rep(expected / 10, 2), tolerance = 1e-10)
  testthat::expect_equal(first$segments$cumulative_signed_distance_discrepancy_metres,
    c(expected - 100, 2 * (expected - 100)), tolerance = 1e-9)
})

testthat::test_that("temporal states distinguish stationary, duplicates, gaps, and invalid time", {
  samples <- measurement_fixture(
    latitude = c(0, 0, 0, 0, 0, 0),
    longitude = c(0, 0, 0.001, 0.002, 0.003, 0.004),
    time_seconds = c(0, 5, 5, 8, 1008, NA_real_),
    distance_metres = c(0, 0, 10, 20, 30, 40)
  )
  segments <- measure_gps_track(samples)$segments
  testthat::expect_equal(segments$temporal_status,
    c("POSITIVE", "ZERO", "POSITIVE", "POSITIVE", "MISSING_OR_NONFINITE"))
  testthat::expect_true(segments$stationary_recorded_position[[1]])
  testthat::expect_true(segments$repeated_timestamp[[2]])
  testthat::expect_true(is.na(segments$implied_geographic_speed_metres_per_second[[2]]))
  testthat::expect_equal(segments$elapsed_time_difference_seconds[[4]], 1000)
  testthat::expect_true(is.na(segments$elapsed_time_difference_seconds[[5]]))
})

testthat::test_that("invalid coordinate and distance evidence remains missing rather than zero", {
  samples <- measurement_fixture(
    latitude = c(0, NA_real_, Inf, 91, 0, 0),
    longitude = c(0, 1, 2, 3, 179.9, -179.9),
    time_seconds = 0:5,
    distance_metres = c(0, NA_real_, 2, 1, 1, 1)
  )
  measured <- measure_gps_track(samples)
  testthat::expect_equal(measured$observations$coordinate_valid,
    c(TRUE, FALSE, FALSE, FALSE, TRUE, TRUE))
  testthat::expect_true(all(is.na(measured$segments$geographic_displacement_metres[1:4])))
  antimeridian_expected <- 6371008.8 * pi / 180 * 0.2
  testthat::expect_equal(measured$segments$geographic_displacement_metres[[5]],
    antimeridian_expected, tolerance = 1e-7)
  testthat::expect_equal(measured$segments$reported_distance_status,
    c("MISSING_OR_NONFINITE", "MISSING_OR_NONFINITE", "DECREASING", "ZERO", "ZERO"))
})

testthat::test_that("bearings use circular differences and degenerate geometry is undefined", {
  testthat::expect_equal(gps_measure_absolute_bearing_change_degrees(359, 1), 2)
  testthat::expect_equal(gps_measure_absolute_bearing_change_degrees(1, 359), 2)
  testthat::expect_true(is.na(gps_measure_initial_bearing_degrees(0, 0, 0, 0)))
  samples <- measurement_fixture(
    latitude = c(0, 0, 0.001), longitude = c(0, 0, 0),
    time_seconds = c(0, 1, 2), distance_metres = c(0, 0, 100)
  )
  segments <- measure_gps_track(samples)$segments
  testthat::expect_true(is.na(segments$initial_bearing_degrees[[1]]))
  testthat::expect_equal(segments$initial_bearing_degrees[[2]], 0, tolerance = 1e-12)
  testthat::expect_true(is.na(segments$bearing_change_degrees[[2]]))
})

testthat::test_that("distance states and strict accumulation preserve missing evidence", {
  samples <- measurement_fixture(
    latitude = rep(0, 5), longitude = seq(0, 0.004, length.out = 5),
    time_seconds = 0:4, distance_metres = c(10, 10, 9, NA_real_, 20)
  )
  segments <- measure_gps_track(samples)$segments
  testthat::expect_equal(segments$reported_distance_status,
    c("ZERO", "DECREASING", "MISSING_OR_NONFINITE", "MISSING_OR_NONFINITE"))
  testthat::expect_true(all(is.na(segments$cumulative_signed_distance_discrepancy_metres[3:4])))
  testthat::expect_false(is.na(segments$cumulative_signed_distance_discrepancy_metres[[2]]))
})

testthat::test_that("activity boundaries and interrupted sequences remain explicit", {
  single <- measure_gps_track(measurement_fixture(
    latitude = 1, longitude = 2, time_seconds = NA_real_, distance_metres = NA_real_
  ))
  testthat::expect_true(single$observations$activity_start)
  testthat::expect_true(single$observations$activity_termination)
  testthat::expect_equal(nrow(single$segments), 0L)
  testthat::expect_error(measure_gps_track(transform(measurement_fixture(), activity_id = c("1", "2", "1"))),
    "one non-missing activity")
})

testthat::test_that("input order is preserved and never silently repaired", {
  samples <- measurement_fixture(sample_index = c(3, 1, 2), time_seconds = c(10, 5, 8))
  measured <- measure_gps_track(samples)
  testthat::expect_equal(measured$observations$sample_index, c(3, 1, 2))
  testthat::expect_equal(measured$segments$temporal_status, c("DECREASING", "POSITIVE"))
  testthat::expect_equal(measured$segments$from_sample_index, c(3, 1))
})

testthat::test_that("immutable evidence comparison verifies alignment and values", {
  directory <- tempfile("gps-measurement-evidence-")
  dir.create(directory)
  samples <- measurement_fixture()
  segments <- measure_gps_track(samples)$segments
  columns <- c(
    "activity_id", "from_sample_index", "to_sample_index", "elapsed_time_difference_seconds",
    "geographic_displacement_metres", "implied_geographic_speed_metres_per_second",
    "device_distance_difference_metres", "gps_device_distance_signed_difference_metres",
    "gps_device_distance_absolute_difference_metres",
    "gps_device_distance_relative_discrepancy", "initial_bearing_degrees",
    "bearing_change_degrees", "repeated_coordinate", "repeated_timestamp"
  )
  utils::write.csv(samples, file.path(directory, "reference_window_observations.csv"), row.names = FALSE)
  utils::write.csv(segments[, columns], file.path(directory, "descriptive_segments.csv"), row.names = FALSE)
  result <- gps_measurement_compare_evidence_directory(directory)
  testthat::expect_equal(result$status, "REPRODUCED")
  testthat::expect_equal(result$maximum_absolute_difference, 0)
})
