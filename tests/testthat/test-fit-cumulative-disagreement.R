root <- if (dir.exists("scripts/audits")) "." else "../.."
research <- new.env()
withr::with_dir(root, sys.source("scripts/audits/characterise_fit_cumulative_disagreement.R", research))

testthat::test_that("steps, gradual divergence and oscillation obey accumulation identities", {
  d <- c(4, 0, 0, 1, 1, -2, 2, -2, -4)
  s <- data.frame(signed = d, geographic = 10 + d, reported = 10, seconds = 1)
  a <- research$accumulate_fit(s, rep(TRUE, length(d)))
  testthat::expect_equal(a$cum_signed, c(4, 4, 4, 5, 6, 4, 6, 4, 0))
  testthat::expect_equal(a$cum_signed, a$cum_positive - a$cum_negative)
  testthat::expect_equal(a$cum_absolute, a$cum_positive + a$cum_negative)
  testthat::expect_equal(a$cum_signed, a$cum_geographic - a$cum_reported)
  testthat::expect_equal(research$summarise_fit(s)$cancellation, 1)
  testthat::expect_equal(research$summarise_fit(s[1:5, ])$cancellation, 0)
  testthat::expect_true(is.na(research$summarise_fit(s[2:3, ])$cancellation))
  testthat::expect_true(is.na(research$summarise_fit(s[FALSE, ])$absolute_m_per_pair))
  b <- research$accumulate_fit(s, seq_along(d) != 3)
  testthat::expect_equal(b$cum_signed[1:5], c(4, 4, NA, 1, 2))
})

testthat::test_that("missing position, timer stops, duplicate time and resets do not join sequences", {
  t <- c(0, 1, 2, 3, 3, 4, 95, 96, 97)
  stamp <- function(t) format(as.POSIXct("2020-01-01", tz = "UTC") + t,
                               "%Y-%m-%dT%H:%M:%S", tz = "UTC")
  r <- data.frame(fit_record_index = seq_along(t), timestamp_utc = stamp(t),
                  elapsed_seconds = t, latitude_degrees = c(0, 0, NA, rep(0, 6)),
                  longitude_degrees = 0, distance_metres = c(0, 1, 2, 3, 3, 0, 2, 3, NA))
  events <- data.frame(timestamp_utc = stamp(c(95, 96)), event = "timer", event_type = c("stop", "start"))
  a <- research$measure_fit(r, events, "test")
  testthat::expect_equal(a$sequence, c(1L, NA, NA, NA, NA, 2L, NA, NA))
  testthat::expect_equal(a$cum_signed[6], -2)
  testthat::expect_true(a$endpoint_eligible[7])
  testthat::expect_true(a$missing_reported[8])
})
