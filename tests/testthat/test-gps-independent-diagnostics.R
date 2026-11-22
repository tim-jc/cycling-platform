diagnostic_path <- function(...) {
  path <- file.path(...)
  if (!file.exists(path)) path <- file.path("..", "..", path)
  path
}

source(diagnostic_path("R", "quality", "gps_measurement_foundation.R"))
source(diagnostic_path("R", "quality", "gps_independent_diagnostics.R"))

diagnostic_fixture <- function(
  longitude, latitude = rep(51, length(longitude)),
  time_seconds = seq(0, by = 1, length.out = length(longitude)),
  distance_metres = seq(0, by = 10, length.out = length(longitude)),
  activity_id = "9007199254740993"
) {
  data.frame(
    activity_id = activity_id, sample_index = seq_along(longitude),
    latitude = latitude, longitude = longitude,
    time_seconds = time_seconds, distance_metres = distance_metres,
    stringsAsFactors = FALSE
  )
}

diagnostic_parameters <- function() {
  list(
    spatiotemporal = list(
      gap_seconds = 60, short_interval_seconds = 2,
      stationary_metres = 2, speed_reference_metres_per_second = 25
    ),
    repetition = list(
      minimum_run_observations = 2L, reported_change_reference_metres = 2,
      following_displacement_reference_metres = 20
    ),
    speed = list(
      speed_reference_metres_per_second = 25,
      speed_change_reference_metres_per_second = 20
    ),
    direction = list(
      minimum_displacement_metres = 1, turn_reference_degrees = 45,
      return_direction_tolerance_degrees = 20
    ),
    distance = list(
      absolute_reference_metres = 10, relative_reference = 0.5,
      stagnation_displacement_reference_metres = 5
    )
  )
}

testthat::test_that("the evidence contract preserves lineage and never emits qualification", {
  measured <- measure_gps_track(diagnostic_fixture(c(0, 0.0001, 0.0002, 0.0003)))
  findings <- gps_independent_diagnostics(measured, diagnostic_parameters())
  testthat::expect_true(all(findings$contract_version == GPS_DIAGNOSTIC_CONTRACT_VERSION))
  testthat::expect_setequal(unique(findings$diagnostic_family), c(
    "A_SPATIOTEMPORAL", "B_REPETITION", "C_SPEED", "D_DIRECTION", "E_DISTANCE_CONSISTENCY"
  ))
  testthat::expect_true(all(findings$evidence_state %in% GPS_DIAGNOSTIC_STATES))
  testthat::expect_false(any(grepl("ACCEPTED|UNCERTAIN|REJECTED", unlist(findings), fixed = FALSE)))
  testthat::expect_true(all(findings$activity_id == "9007199254740993"))
  testthat::expect_identical(findings, gps_independent_diagnostics(measured, diagnostic_parameters()))
})

testthat::test_that("spatiotemporal evidence preserves endpoint and gap ambiguity", {
  coffee <- measure_gps_track(diagnostic_fixture(
    c(0, 0), time_seconds = c(0, 300), distance_metres = c(0, 0)
  ))$segments
  result <- gps_diagnostic_spatiotemporal(coffee, 60, 2, 2, 25)
  testthat::expect_equal(result$evidence_state, "LEGITIMATE_BEHAVIOUR_CONSISTENT")
  testthat::expect_equal(result$applicability, "LONG_GAP_NEGLIGIBLE_DISPLACEMENT")

  suspended <- measure_gps_track(diagnostic_fixture(
    c(0, 0.02), time_seconds = c(0, 600), distance_metres = c(0, 1500)
  ))$segments
  result <- gps_diagnostic_spatiotemporal(suspended, 60, 2, 2, 25)
  testthat::expect_equal(result$evidence_state, "CONTRADICTORY_OR_AMBIGUOUS")
  testthat::expect_match(result$missing_evidence, "Connecting geometry")

  jump <- measure_gps_track(diagnostic_fixture(
    c(0, 0.01), time_seconds = c(0, 1), distance_metres = c(0, 10)
  ))$segments
  result <- gps_diagnostic_spatiotemporal(jump, 60, 2, 2, 25)
  testthat::expect_equal(result$evidence_state, "POTENTIALLY_ADVERSE")
})

testthat::test_that("similar speed across different gaps does not imply the same history", {
  short <- measure_gps_track(diagnostic_fixture(
    c(0, 0.001), time_seconds = c(0, 10), distance_metres = c(0, 70)
  ))$segments
  long <- measure_gps_track(diagnostic_fixture(
    c(0, 0.01), time_seconds = c(0, 100), distance_metres = c(0, 700)
  ))$segments
  short_result <- gps_diagnostic_spatiotemporal(short, 60, 2, 2, 25)
  long_result <- gps_diagnostic_spatiotemporal(long, 60, 2, 2, 25)
  testthat::expect_equal(short_result$evidence_state, "LEGITIMATE_BEHAVIOUR_CONSISTENT")
  testthat::expect_equal(long_result$evidence_state, "CONTRADICTORY_OR_AMBIGUOUS")
  testthat::expect_match(long_result$known_limitations, "ferries")
  testthat::expect_match(long_result$contradictory_evidence, "movement histories")
})

testthat::test_that("repetition distinguishes observations without inferring mechanism", {
  duplicate <- measure_gps_track(diagnostic_fixture(
    c(0, 0, 0, 0.00001), time_seconds = c(0, 0, 0, 1),
    distance_metres = c(0, 0, 0, 1)
  ))
  result <- gps_diagnostic_repetition(duplicate$observations, duplicate$segments, 2L, 2, 20)
  testthat::expect_equal(result$evidence_state, "LEGITIMATE_BEHAVIOUR_CONSISTENT")
  testthat::expect_match(result$measured_characteristics, "identical_timestamps=TRUE")

  frozen <- measure_gps_track(diagnostic_fixture(
    c(0, 0, 0, 0.01), time_seconds = 0:3,
    distance_metres = c(0, 10, 20, 30)
  ))
  result <- gps_diagnostic_repetition(frozen$observations, frozen$segments, 2L, 2, 20)
  testthat::expect_equal(result$evidence_state, "CONTRADICTORY_OR_AMBIGUOUS")
  testthat::expect_equal(result$applicability, "REPETITION_WITH_REPORTED_MOVEMENT")

  variation <- measure_gps_track(diagnostic_fixture(c(0, 0.000001, -0.000001, 0)))
  result <- gps_diagnostic_repetition(variation$observations, variation$segments, 2L, 2, 20)
  testthat::expect_equal(result$applicability, "NO_RUN_AT_SELECTED_LENGTH")
  testthat::expect_equal(result$evidence_state, "UNINFORMATIVE")
})

testthat::test_that("speed evidence is adverse only about recorded connecting movement", {
  ordinary <- measure_gps_track(diagnostic_fixture(c(0, 0.0001, 0.0002)))$segments
  result <- gps_diagnostic_speed(ordinary, 25, 20)
  testthat::expect_true(all(result$evidence_state == "LEGITIMATE_BEHAVIOUR_CONSISTENT"))
  testthat::expect_match(result$interpretation[[1]], "cannot establish")

  excursion <- measure_gps_track(diagnostic_fixture(c(0, 0.01, 0.0101)))$segments
  result <- gps_diagnostic_speed(excursion, 25, 20)
  testthat::expect_true(any(result$evidence_state == "POTENTIALLY_ADVERSE"))
  testthat::expect_match(result$interpretation[result$evidence_state == "POTENTIALLY_ADVERSE"][[1]], "does not identify")

  zero_time <- measure_gps_track(diagnostic_fixture(c(0, 0.001), time_seconds = c(0, 0)))$segments
  result <- gps_diagnostic_speed(zero_time, 25, 20)
  testthat::expect_equal(result$evidence_state, "UNINFORMATIVE")
})

testthat::test_that("directional sequences identify patterns and retain legitimate alternatives", {
  straight <- measure_gps_track(diagnostic_fixture(c(0, 0.0001, 0.0002, 0.0003)))$segments
  result <- gps_diagnostic_directional_sequence(straight, 1, 45, 20)
  testthat::expect_equal(result$evidence_state, "LEGITIMATE_BEHAVIOUR_CONSISTENT")

  excursion <- measure_gps_track(diagnostic_fixture(
    longitude = c(0, 0, 0.001, 0.001),
    latitude = c(51, 51.0001, 51.0001, 51.0002)
  ))$segments
  result <- gps_diagnostic_directional_sequence(excursion, 1, 45, 20)
  testthat::expect_equal(result$applicability, "PAIRED_DEPARTURE_AND_DIRECTIONAL_RETURN")
  testthat::expect_equal(result$evidence_state, "CONTRADICTORY_OR_AMBIGUOUS")
  testthat::expect_match(result$known_limitations, "Hairpins")

  tiny <- measure_gps_track(diagnostic_fixture(c(0, 0, 0, 0)))$segments
  result <- gps_diagnostic_directional_sequence(tiny, 1, 45, 20)
  testthat::expect_equal(result$evidence_state, "UNINFORMATIVE")
})

testthat::test_that("distance consistency exposes disagreement without choosing truth", {
  clean <- measure_gps_track(diagnostic_fixture(
    c(0, 0.0001), distance_metres = c(0, 7)
  ))$segments
  result <- gps_diagnostic_distance_consistency(clean, 10, 0.5, 5)
  testthat::expect_equal(result$evidence_state, "LEGITIMATE_BEHAVIOUR_CONSISTENT")

  stagnant <- measure_gps_track(diagnostic_fixture(
    c(0, 0.001), distance_metres = c(0, 0)
  ))$segments
  result <- gps_diagnostic_distance_consistency(stagnant, 10, 0.5, 5)
  testthat::expect_equal(result$evidence_state, "POTENTIALLY_ADVERSE")
  testthat::expect_match(result$interpretation, "neither identifies")

  missing <- measure_gps_track(diagnostic_fixture(
    c(0, 0.001), distance_metres = c(0, NA_real_)
  ))$segments
  result <- gps_diagnostic_distance_consistency(missing, 10, 0.5, 5)
  testthat::expect_equal(result$evidence_state, "UNINFORMATIVE")
})

testthat::test_that("exploratory parameters are explicit and sensitivity remains visible", {
  segments <- measure_gps_track(diagnostic_fixture(c(0, 0.0005)))$segments
  lower <- gps_diagnostic_speed(segments, 20, 20)
  higher <- gps_diagnostic_speed(segments, 100, 100)
  testthat::expect_false(identical(lower$evidence_state, higher$evidence_state))
  testthat::expect_match(lower$parameter_values, "speed_reference_metres_per_second=20")
  testthat::expect_error(gps_diagnostic_speed(segments), "argument")
})

testthat::test_that("antimeridian and input ordering retain foundation semantics", {
  samples <- diagnostic_fixture(c(179.999, -179.999, -179.998, -179.997))
  measured <- measure_gps_track(samples)
  result <- gps_independent_diagnostics(measured, diagnostic_parameters())
  testthat::expect_true(all(result$activity_id == samples$activity_id[[1L]]))
  testthat::expect_equal(measured$segments$from_sample_index, 1:3)
  testthat::expect_true(all(is.finite(measured$segments$geographic_displacement_metres)))
})
