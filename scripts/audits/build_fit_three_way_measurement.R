#!/usr/bin/env Rscript

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2L) {
  stop("Usage: build_fit_three_way_measurement.R <decoded-root> <output-directory>", call. = FALSE)
}

repo <- normalizePath(getwd(), winslash = "/", mustWork = TRUE)
source(file.path(repo, "R", "quality", "gps_measurement_foundation.R"))
source(file.path(repo, "scripts", "audits", "fit_three_way_measurement_functions.R"))
decoded_root <- normalizePath(path.expand(args[[1L]]), winslash = "/", mustWork = TRUE)
output <- path.expand(args[[2L]])
if (file.exists(output)) stop("Refusing existing output destination: ", output, call. = FALSE)
dir.create(output, recursive = TRUE, showWarnings = FALSE)

read_csv <- function(path, ...) utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE, ...)
write_csv <- function(x, name) {
  path <- file.path(output, name)
  utils::write.csv(x, path, row.names = FALSE, na = "")
  invisible(path)
}
sha256 <- function(path) digest::digest(path, algo = "sha256", file = TRUE)
parse_utc <- function(x) as.POSIXct(sub("\\+00:00$", "", x), format = "%Y-%m-%dT%H:%M:%S", tz = "UTC")
safe_cor <- function(x, y) {
  valid <- is.finite(x) & is.finite(y)
  if (sum(valid) < 2L || stats::sd(x[valid]) == 0 || stats::sd(y[valid]) == 0) return(NA_real_)
  stats::cor(x[valid], y[valid])
}
safe_mean <- function(x) if (any(is.finite(x))) mean(x, na.rm = TRUE) else NA_real_
safe_median <- function(x) if (any(is.finite(x))) stats::median(x, na.rm = TRUE) else NA_real_
safe_max <- function(x) if (any(is.finite(x))) max(x, na.rm = TRUE) else NA_real_

cases <- data.frame(
  activity_id = c("15562928333", "31690375", "1128729284", "44605096"),
  case_key = c("kingston", "cannon_street", "underground_car_park", "ordinary_control"),
  device = c("Garmin Edge 830", "Garmin Edge 800", "Garmin Edge 520", "Garmin Edge 800"),
  fit_path = c(
    "/Users/tim/Documents/Cycling/Rides Archive/2025/2025-08-23-05-05-11.fit",
    "/Users/tim/Documents/Cycling/Rides Archive/2011/2011-12-20-17-07-00.fit",
    "/Users/tim/Documents/Cycling/Rides Archive/2017/2017-08-10-08-02-29.fit",
    "/Users/tim/Documents/Cycling/Rides Archive/2013/2013-03-14-07-38-28.fit"
  ),
  stringsAsFactors = FALSE
)

focuses <- data.frame(
  activity_id = c("15562928333", "15562928333", "31690375", "1128729284", "44605096"),
  focus_key = c("kingston_reacquisition", "reading_gap", "cannon_displacement", "car_park", "ordinary_discrepancy"),
  platform_from_sample = c(1448L, 10415L, 80L, 350L, 775L),
  platform_to_sample = c(1477L, 10425L, 115L, 375L, 795L),
  fit_from_record = c(1448L, 10415L, 81L, 350L, 775L),
  fit_to_record = c(1477L, 10425L, 116L, 375L, 795L),
  stringsAsFactors = FALSE
)

manifest_dirs <- c(
  "/Users/tim/Documents/Cycling/audits/garmin-fit-strava-provenance-v1-15562928333-2026-11-23",
  "/Users/tim/Documents/Cycling/audits/gps-fit-archive-reconnaissance-v1-2026-11-23",
  "/Users/tim/Documents/Cycling/audits/gps-fit-cross-activity-provenance-v1-2026-11-24"
)
manifest_checks <- lapply(manifest_dirs, function(directory) {
  manifest_path <- file.path(directory, "file_manifest.csv")
  manifest <- read_csv(manifest_path)
  paths <- file.path(directory, manifest$path)
  actual <- vapply(paths, sha256, character(1))
  if (any(!file.exists(paths)) || any(unname(actual) != manifest$sha256)) stop("Manifest failure: ", directory)
  data.frame(path = manifest_path, entries = nrow(manifest), manifest_sha256 = sha256(manifest_path), status = "PASS")
})
write_csv(do.call(rbind, manifest_checks), "source_manifest_verification.csv")

inventories <- list()
coverage <- list()
method_summary <- list()
sampling_summary <- list()
focused_rows <- list()
representative <- list()
source_inventory <- list()
timer_summary <- list()
alignment_summary <- list()
common_summary <- list()
continuity_sensitivity <- list()
lag_summary <- list()
lap_summary <- list()
session_summary <- list()
device_sensor_inventory <- list()

for (i in seq_len(nrow(cases))) {
  case <- cases[i, ]
  decoded <- file.path(decoded_root, case$activity_id)
  identity <- read_csv(file.path(decoded, "fit_source_identity.csv"))
  if (identity$sha256[[1L]] != sha256(case$fit_path)) stop("FIT hash mismatch: ", case$activity_id)
  records <- read_csv(file.path(decoded, "fit_records.csv"), colClasses = c(timestamp_utc = "character"))
  events <- read_csv(file.path(decoded, "fit_events.csv"), colClasses = c(timestamp_utc = "character"))
  inventory <- read_csv(file.path(decoded, "fit_message_field_inventory.csv"))
  laps <- read_csv(file.path(decoded, "fit_laps.csv"))
  summaries <- read_csv(file.path(decoded, "fit_summary_fields.csv"))
  devices <- read_csv(file.path(decoded, "fit_devices.csv"))
  inventory$activity_id <- case$activity_id
  inventories[[case$case_key]] <- inventory
  laps$activity_id <- case$activity_id
  lap_summary[[case$case_key]] <- laps
  session_rows <- summaries[summaries$message == "session", ]
  session_rows$activity_id <- case$activity_id
  session_summary[[case$case_key]] <- session_rows
  devices$activity_id <- case$activity_id
  device_sensor_inventory[[case$case_key]] <- devices

  timestamps <- parse_utc(records$timestamp_utc)
  first_timestamp <- timestamps[[1L]]
  events$time_seconds <- as.numeric(parse_utc(events$timestamp_utc) - first_timestamp, units = "secs")
  speed_equal <- isTRUE(all.equal(
    records$speed_metres_per_second, records$enhanced_speed_metres_per_second,
    tolerance = 0, check.attributes = FALSE
  ))
  chosen_speed <- ifelse(
    is.finite(records$enhanced_speed_metres_per_second),
    records$enhanced_speed_metres_per_second, records$speed_metres_per_second
  )
  measurement_records <- data.frame(
    activity_id = case$activity_id, sample_index = records$fit_record_index,
    time_seconds = records$elapsed_seconds, latitude = records$latitude_degrees,
    longitude = records$longitude_degrees, reported_distance_metres = records$distance_metres,
    recorded_speed_metres_per_second = chosen_speed, stringsAsFactors = FALSE
  )
  segments <- fit_three_way_segments(measurement_records, events, max_continuous_seconds = 30)
  segments$activity_id <- case$activity_id
  segments$case_key <- case$case_key
  segments$cumulative_geographic_minus_reported_metres <- fit_contiguous_cumulative(
    segments$gps_device_distance_signed_difference_metres, segments$integration_eligible)
  segments$cumulative_reported_minus_integrated_trapezoidal_metres <- fit_contiguous_cumulative(
    segments$reported_minus_integrated_trapezoidal_metres, segments$integration_eligible)

  inventories[[paste0(case$case_key, "_speed")]] <- data.frame(
    activity_id = case$activity_id, device = case$device, record_count = nrow(records),
    timestamp_count = sum(nzchar(records$timestamp_utc)),
    position_count = sum(is.finite(records$latitude_degrees) & is.finite(records$longitude_degrees)),
    distance_count = sum(is.finite(records$distance_metres)),
    speed_count = sum(is.finite(records$speed_metres_per_second)),
    enhanced_speed_count = sum(is.finite(records$enhanced_speed_metres_per_second)),
    speed_enhanced_exactly_equal = speed_equal,
    recorded_zero_speed_count = sum(chosen_speed == 0, na.rm = TRUE),
    minimum_positive_speed_increment = {
      values <- sort(unique(chosen_speed[is.finite(chosen_speed)]));
      differences <- diff(values); if (any(differences > 0)) min(differences[differences > 0]) else NA_real_
    }, stringsAsFactors = FALSE
  )

  eligible <- segments$integration_eligible
  common <- eligible & is.finite(segments$geographic_displacement_metres) &
    is.finite(segments$device_distance_difference_metres)
  coverage[[case$case_key]] <- data.frame(
    activity_id = case$activity_id, case_key = case$case_key,
    total_intervals = nrow(segments), eligible_speed_intervals = sum(eligible),
    common_three_way_intervals = sum(common),
    eligible_elapsed_seconds = sum(segments$elapsed_time_difference_seconds[eligible], na.rm = TRUE),
    common_elapsed_seconds = sum(segments$elapsed_time_difference_seconds[common], na.rm = TRUE),
    missing_position_intervals = sum(!is.finite(segments$geographic_displacement_metres)),
    missing_speed_intervals = sum(segments$eligibility_reason == "MISSING_SPEED"),
    nonpositive_time_intervals = sum(segments$eligibility_reason == "NONPOSITIVE_ELAPSED_TIME"),
    long_intervals = sum(segments$eligibility_reason == "LONG_INTERVAL"),
    timer_event_intervals = sum(segments$eligibility_reason == "TIMER_EVENT_WITHIN_INTERVAL"),
    distance_reset_intervals = sum(segments$device_distance_difference_metres < 0, na.rm = TRUE),
    stringsAsFactors = FALSE
  )

  methods <- c("previous", "subsequent", "trapezoidal")
  method_summary[[case$case_key]] <- do.call(rbind, lapply(methods, function(method) {
    integrated <- segments[[paste0("integrated_speed_", method, "_metres")]]
    valid <- eligible & is.finite(segments$device_distance_difference_metres) & is.finite(integrated)
    residual <- segments$device_distance_difference_metres[valid] - integrated[valid]
    data.frame(
      activity_id = case$activity_id, case_key = case$case_key, method = method,
      interval_count = sum(valid), reported_distance_metres = sum(segments$device_distance_difference_metres[valid]),
      integrated_speed_metres = sum(integrated[valid]), signed_difference_metres = sum(residual),
      mean_signed_difference_metres = safe_mean(residual), mean_absolute_difference_metres = safe_mean(abs(residual)),
      median_absolute_difference_metres = safe_median(abs(residual)), maximum_absolute_difference_metres = safe_max(abs(residual)),
      correlation = safe_cor(segments$device_distance_difference_metres[valid], integrated[valid]),
      stringsAsFactors = FALSE
    )
  }))

  alignment_groups <- list(
    all_eligible = eligible,
    one_second = eligible & segments$elapsed_time_difference_seconds == 1,
    zero_recorded_speed = eligible & segments$recorded_speed_to_metres_per_second == 0,
    positive_recorded_speed = eligible & segments$recorded_speed_to_metres_per_second > 0
  )
  alignment_summary[[case$case_key]] <- do.call(rbind, lapply(names(alignment_groups), function(group) {
    valid <- alignment_groups[[group]] & is.finite(segments$reported_distance_implied_speed_metres_per_second)
    residual_previous <- segments$reported_distance_implied_speed_metres_per_second[valid] -
      segments$recorded_speed_from_metres_per_second[valid]
    residual_subsequent <- segments$reported_distance_implied_speed_metres_per_second[valid] -
      segments$recorded_speed_to_metres_per_second[valid]
    data.frame(
      activity_id = case$activity_id, case_key = case$case_key, interval_group = group,
      interval_count = sum(valid),
      previous_speed_correlation = safe_cor(segments$reported_distance_implied_speed_metres_per_second[valid],
                                            segments$recorded_speed_from_metres_per_second[valid]),
      subsequent_speed_correlation = safe_cor(segments$reported_distance_implied_speed_metres_per_second[valid],
                                              segments$recorded_speed_to_metres_per_second[valid]),
      previous_mean_absolute_speed_difference = safe_mean(abs(residual_previous)),
      subsequent_mean_absolute_speed_difference = safe_mean(abs(residual_subsequent)),
      previous_within_0_01_metres_per_second = safe_mean(abs(residual_previous) <= 0.01),
      subsequent_within_0_01_metres_per_second = safe_mean(abs(residual_subsequent) <= 0.01),
      stringsAsFactors = FALSE
    )
  }))

  one_second_segments <- which(eligible & segments$elapsed_time_difference_seconds == 1 &
                                is.finite(segments$reported_distance_implied_speed_metres_per_second))
  lag_summary[[case$case_key]] <- do.call(rbind, lapply(-3:3, function(lag) {
    candidate_index <- segments$to_sample_index[one_second_segments] + lag
    in_range <- candidate_index >= 1L & candidate_index <= nrow(measurement_records)
    source_time <- measurement_records$time_seconds[segments$to_sample_index[one_second_segments]]
    candidate_time <- rep(NA_real_, length(candidate_index))
    candidate_speed <- rep(NA_real_, length(candidate_index))
    candidate_time[in_range] <- measurement_records$time_seconds[candidate_index[in_range]]
    candidate_speed[in_range] <- measurement_records$recorded_speed_metres_per_second[candidate_index[in_range]]
    valid <- in_range & is.finite(candidate_speed) & is.finite(candidate_time) &
      candidate_time - source_time == lag
    target <- segments$reported_distance_implied_speed_metres_per_second[one_second_segments][valid]
    speed <- candidate_speed[valid]
    data.frame(
      activity_id = case$activity_id, case_key = case$case_key, speed_time_lag_seconds = lag,
      interval_count = sum(valid), correlation = safe_cor(target, speed),
      mean_absolute_speed_difference = safe_mean(abs(target - speed)), stringsAsFactors = FALSE
    )
  }))

  common_summary[[case$case_key]] <- data.frame(
    activity_id = case$activity_id, case_key = case$case_key,
    interval_count = sum(common), elapsed_seconds = sum(segments$elapsed_time_difference_seconds[common]),
    geographic_distance_metres = sum(segments$geographic_displacement_metres[common]),
    reported_distance_metres = sum(segments$device_distance_difference_metres[common]),
    integrated_trapezoidal_metres = sum(segments$integrated_speed_trapezoidal_metres[common]),
    geographic_minus_reported_metres = sum(segments$gps_device_distance_signed_difference_metres[common]),
    geographic_minus_integrated_metres = sum(segments$geographic_minus_integrated_trapezoidal_metres[common]),
    reported_minus_integrated_metres = sum(segments$reported_minus_integrated_trapezoidal_metres[common]),
    mean_absolute_geographic_minus_reported_metres = safe_mean(abs(segments$gps_device_distance_signed_difference_metres[common])),
    mean_absolute_geographic_minus_integrated_metres = safe_mean(abs(segments$geographic_minus_integrated_trapezoidal_metres[common])),
    mean_absolute_reported_minus_integrated_metres = safe_mean(abs(segments$reported_minus_integrated_trapezoidal_metres[common])),
    stringsAsFactors = FALSE
  )

  continuity_sensitivity[[case$case_key]] <- do.call(rbind, lapply(c(10, 30, 60), function(limit) {
    candidate <- fit_three_way_segments(measurement_records, events, max_continuous_seconds = limit)
    valid <- candidate$integration_eligible & is.finite(candidate$device_distance_difference_metres) &
      is.finite(candidate$integrated_speed_trapezoidal_metres)
    residual <- candidate$device_distance_difference_metres[valid] - candidate$integrated_speed_trapezoidal_metres[valid]
    data.frame(
      activity_id = case$activity_id, case_key = case$case_key, maximum_continuous_seconds = limit,
      interval_count = sum(valid), elapsed_seconds = sum(candidate$elapsed_time_difference_seconds[valid]),
      signed_difference_metres = sum(residual), mean_absolute_difference_metres = safe_mean(abs(residual)),
      stringsAsFactors = FALSE
    )
  }))

  elapsed_band <- cut(segments$elapsed_time_difference_seconds, c(-Inf, 1, 2, 5, 10, 30, Inf), right = TRUE)
  speed_band <- cut(segments$recorded_speed_to_metres_per_second, c(-Inf, 0, 2, 5, 10, Inf), right = TRUE)
  band_frame <- data.frame(elapsed_band, speed_band,
                           residual = segments$reported_minus_integrated_trapezoidal_metres,
                           eligible = eligible)
  band_frame <- band_frame[band_frame$eligible & is.finite(band_frame$residual), ]
  if (nrow(band_frame)) {
    sampling_summary[[case$case_key]] <- do.call(rbind, lapply(split(band_frame, list(band_frame$elapsed_band, band_frame$speed_band), drop = TRUE), function(rows) {
      data.frame(activity_id = case$activity_id, case_key = case$case_key,
                 elapsed_band = as.character(rows$elapsed_band[[1L]]), speed_band = as.character(rows$speed_band[[1L]]),
                 interval_count = nrow(rows), mean_signed_difference_metres = mean(rows$residual),
                 mean_absolute_difference_metres = mean(abs(rows$residual)), stringsAsFactors = FALSE)
    }))
  }

  case_focus <- focuses[focuses$activity_id == case$activity_id, ]
  for (j in seq_len(nrow(case_focus))) {
    focus <- case_focus[j, ]
    rows <- segments[segments$from_sample_index >= focus$fit_from_record & segments$to_sample_index <= focus$fit_to_record, ]
    rows$focus_key <- focus$focus_key
    rows$platform_reference_from_sample <- focus$platform_from_sample
    rows$platform_reference_to_sample <- focus$platform_to_sample
    focused_rows[[focus$focus_key]] <- rows
    write_csv(rows, paste0(focus$focus_key, "_intervals.csv"))

    observations <- measurement_records[
      measurement_records$sample_index >= focus$fit_from_record &
        measurement_records$sample_index <= focus$fit_to_record, ]
    grDevices::pdf(file.path(output, paste0(focus$focus_key, "_track.pdf")), width = 8, height = 7)
    valid_position <- is.finite(observations$latitude) & is.finite(observations$longitude)
    plot(observations$longitude[valid_position], observations$latitude[valid_position],
         type = "n", xlab = "Longitude", ylab = "Latitude",
         main = paste(focus$focus_key, "FIT positions (no missing-position bridges)"))
    if (nrow(observations) > 1L) {
      for (k in seq_len(nrow(observations) - 1L)) {
        if (valid_position[[k]] && valid_position[[k + 1L]]) {
          lines(observations$longitude[c(k, k + 1L)], observations$latitude[c(k, k + 1L)], col = "#0072B2")
        }
      }
    }
    points(observations$longitude[valid_position], observations$latitude[valid_position], pch = 16, col = "#D55E00")
    text(observations$longitude[valid_position], observations$latitude[valid_position],
         labels = observations$sample_index[valid_position], pos = 3, cex = 0.55)
    dev.off()

    grDevices::pdf(file.path(output, paste0(focus$focus_key, "_measurement_comparison.pdf")), width = 10, height = 11)
    old <- par(mfrow = c(4, 1), mar = c(3, 4, 2, 1))
    plot(rows$to_sample_index, rows$recorded_speed_to_metres_per_second, type = "l", col = "#0072B2",
         xlab = "FIT record index", ylab = "m/s", main = paste(focus$focus_key, "recorded and implied speed"))
    lines(rows$to_sample_index, rows$reported_distance_implied_speed_metres_per_second, col = "#D55E00")
    lines(rows$to_sample_index, rows$implied_geographic_speed_metres_per_second, col = "#009E73")
    legend("topright", c("recorded speed", "reported-distance implied", "geographic implied"),
           col = c("#0072B2", "#D55E00", "#009E73"), lty = 1, bty = "n", cex = 0.8)
    matplot(rows$to_sample_index,
            cbind(rows$geographic_displacement_metres, rows$device_distance_difference_metres,
                  rows$integrated_speed_trapezoidal_metres), type = "l", lty = 1,
            col = c("#009E73", "#D55E00", "#0072B2"), xlab = "FIT record index", ylab = "metres",
            main = "Interval movement representations")
    legend("topright", c("geographic", "reported", "integrated speed"),
           col = c("#009E73", "#D55E00", "#0072B2"), lty = 1, bty = "n", cex = 0.8)
    matplot(rows$to_sample_index,
            cbind(rows$gps_device_distance_signed_difference_metres,
                  rows$geographic_minus_integrated_trapezoidal_metres,
                  rows$reported_minus_integrated_trapezoidal_metres), type = "l", lty = 1,
            col = c("#CC79A7", "#009E73", "#0072B2"), xlab = "FIT record index", ylab = "metres",
            main = "Pairwise signed differences")
    abline(h = 0, col = "grey70")
    matplot(rows$to_sample_index,
            cbind(rows$cumulative_geographic_minus_reported_metres,
                  rows$cumulative_reported_minus_integrated_trapezoidal_metres),
            type = "l", lty = 1, col = c("#CC79A7", "#0072B2"),
            xlab = "FIT record index", ylab = "metres", main = "Contiguous eligible accumulation")
    abline(h = 0, col = "grey70")
    par(old)
    dev.off()
  }

  valid_rep <- eligible & is.finite(segments$reported_minus_integrated_trapezoidal_metres)
  order_disagree <- order(abs(segments$reported_minus_integrated_trapezoidal_metres), decreasing = TRUE, na.last = NA)
  order_agree <- order(abs(segments$reported_minus_integrated_trapezoidal_metres), decreasing = FALSE, na.last = NA)
  chosen <- unique(c(head(order_disagree, 10L), head(order_agree, 10L)))
  representative[[case$case_key]] <- segments[chosen, c(
    "activity_id", "case_key", "from_sample_index", "to_sample_index", "elapsed_time_difference_seconds",
    "geographic_displacement_metres", "device_distance_difference_metres",
    "recorded_speed_from_metres_per_second", "recorded_speed_to_metres_per_second",
    "integrated_speed_trapezoidal_metres", "gps_device_distance_signed_difference_metres",
    "reported_minus_integrated_trapezoidal_metres", "integration_eligible", "eligibility_reason"
  )]
  timer_summary[[case$case_key]] <- events[events$event == "timer", c("timestamp_utc", "event", "event_type", "timer_trigger", "time_seconds")]
  timer_summary[[case$case_key]]$activity_id <- case$activity_id
  source_inventory[[case$case_key]] <- data.frame(
    activity_id = case$activity_id, case_key = case$case_key, device = case$device,
    fit_path = case$fit_path, fit_size_bytes = file.info(case$fit_path)$size,
    fit_sha256 = sha256(case$fit_path), decoder_manifest_sha256 = sha256(file.path(decoded, "decoder_manifest.csv")),
    crc_check = identity$crc_check[[1L]], stringsAsFactors = FALSE
  )
}

speed_inventory <- do.call(rbind, inventories[grepl("_speed$", names(inventories))])
field_inventory <- do.call(rbind, inventories[!grepl("_speed$", names(inventories))])
write_csv(speed_inventory, "speed_field_inventory.csv")
write_csv(field_inventory, "fit_message_field_inventory.csv")
write_csv(do.call(rbind, coverage), "interval_eligibility_coverage.csv")
write_csv(do.call(rbind, method_summary), "integration_method_summary.csv")
write_csv(do.call(rbind, sampling_summary), "sampling_speed_band_summary.csv")
write_csv(do.call(rbind, representative), "representative_intervals.csv")
write_csv(do.call(rbind, timer_summary), "timer_events.csv")
write_csv(do.call(rbind, source_inventory), "source_inventory.csv")
write_csv(do.call(rbind, alignment_summary), "speed_reported_alignment_summary.csv")
write_csv(do.call(rbind, common_summary), "three_way_common_support_summary.csv")
write_csv(do.call(rbind, continuity_sensitivity), "continuity_sensitivity.csv")
write_csv(do.call(rbind, lag_summary), "speed_lag_summary.csv")
write_csv(do.call(rbind, lap_summary), "fit_lap_summary.csv")
write_csv(do.call(rbind, session_summary), "fit_session_fields.csv")
write_csv(do.call(rbind, device_sensor_inventory), "fit_device_sensor_inventory.csv")
write_csv(focuses, "focus_reference_mapping.csv")

scripts <- c("decode_fit_three_way_measurement.py", "fit_three_way_measurement_functions.R", "build_fit_three_way_measurement.R")
for (script in scripts) file.copy(file.path(repo, "scripts", "audits", script), file.path(output, script))
file.copy(file.path(repo, "scripts", "audits", "requirements-fit-provenance.txt"), file.path(output, "requirements-fit-provenance.txt"))
file.copy(file.path(repo, "tests", "testthat", "test-fit-three-way-measurement.R"),
          file.path(output, "test-fit-three-way-measurement.R"))
