three_way_path <- function(...) {
  path <- file.path(...)
  if (!file.exists(path)) path <- file.path("..", "..", path)
  path
}

source(three_way_path("R", "quality", "gps_measurement_foundation.R"))
source(three_way_path("scripts", "audits", "fit_three_way_measurement_functions.R"))

fixture <- function(time = c(0, 1, 2), distance = c(0, 2, 6), speed = c(2, 4, 6)) {
  data.frame(
    activity_id = "fixture", sample_index = seq_along(time), time_seconds = time,
    latitude = rep(51, length(time)), longitude = seq(0, by = 0.00001, length.out = length(time)),
    reported_distance_metres = distance, recorded_speed_metres_per_second = speed
  )
}

testthat::test_that("constant and changing speed integration conventions are explicit", {
  constant <- fit_three_way_segments(fixture(distance = c(0, 2, 4), speed = c(2, 2, 2)))
  testthat::expect_equal(constant$integrated_speed_previous_metres, c(2, 2))
  testthat::expect_equal(constant$integrated_speed_subsequent_metres, c(2, 2))
  testthat::expect_equal(constant$integrated_speed_trapezoidal_metres, c(2, 2))
  changing <- fit_three_way_segments(fixture())
  testthat::expect_equal(changing$integrated_speed_previous_metres, c(2, 4))
  testthat::expect_equal(changing$integrated_speed_subsequent_metres, c(4, 6))
  testthat::expect_equal(changing$integrated_speed_trapezoidal_metres, c(3, 5))
})

testthat::test_that("missing speed, duplicate timestamps and long intervals are unavailable", {
  missing <- fixture(speed = c(2, NA, 2))
  measured <- fit_three_way_segments(missing)
  testthat::expect_false(any(measured$integration_eligible))
  duplicate <- fit_three_way_segments(fixture(time = c(0, 0, 1)))
  testthat::expect_equal(duplicate$eligibility_reason[[1]], "NONPOSITIVE_ELAPSED_TIME")
  interrupted <- fit_three_way_segments(fixture(time = c(0, 60, 61)))
  testthat::expect_equal(interrupted$eligibility_reason[[1]], "LONG_INTERVAL")
  testthat::expect_true(is.na(interrupted$integrated_speed_trapezoidal_metres[[1]]))
})

testthat::test_that("timer events exclude otherwise eligible intervals", {
  events <- data.frame(time_seconds = 1, event = "timer", event_type = "stop")
  measured <- fit_three_way_segments(fixture(), events)
  testthat::expect_false(measured$integration_eligible[[1]])
  testthat::expect_equal(measured$eligibility_reason[[1]], "TIMER_EVENT_WITHIN_INTERVAL")
})

testthat::test_that("contiguous accumulation restarts after unavailable evidence", {
  result <- fit_contiguous_cumulative(c(1, 2, 3, 4), c(TRUE, TRUE, FALSE, TRUE))
  testthat::expect_equal(result, c(1, 3, NA, 4))
})
