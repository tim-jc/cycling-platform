fit_three_way_segments <- function(records, timer_events = NULL, max_continuous_seconds = 30) {
  required <- c("activity_id", "sample_index", "time_seconds", "latitude", "longitude",
                "reported_distance_metres", "recorded_speed_metres_per_second")
  missing <- setdiff(required, names(records))
  if (length(missing)) stop("Missing required columns: ", paste(missing, collapse = ", "), call. = FALSE)
  if (nrow(records) < 2L) return(data.frame())

  measured <- measure_gps_track(data.frame(
    activity_id = as.character(records$activity_id), sample_index = records$sample_index,
    latitude = records$latitude, longitude = records$longitude,
    time_seconds = records$time_seconds, distance_metres = records$reported_distance_metres,
    stringsAsFactors = FALSE
  ))$segments
  measured$recorded_speed_from_metres_per_second <- head(records$recorded_speed_metres_per_second, -1L)
  measured$recorded_speed_to_metres_per_second <- tail(records$recorded_speed_metres_per_second, -1L)
  measured$reported_distance_implied_speed_metres_per_second <- ifelse(
    is.finite(measured$device_distance_difference_metres) &
      is.finite(measured$elapsed_time_difference_seconds) & measured$elapsed_time_difference_seconds > 0,
    measured$device_distance_difference_metres / measured$elapsed_time_difference_seconds, NA_real_
  )
  measured$timer_event_within_interval <- FALSE
  if (!is.null(timer_events) && nrow(timer_events)) {
    event_times <- timer_events$time_seconds[
      timer_events$event == "timer" & timer_events$event_type %in% c("stop", "stop_all", "start") &
        is.finite(timer_events$time_seconds)
    ]
    measured$timer_event_within_interval <- vapply(seq_len(nrow(measured)), function(i) {
      any(event_times > records$time_seconds[[i]] & event_times <= records$time_seconds[[i + 1L]])
    }, logical(1))
  }
  measured$integration_eligible <-
    is.finite(measured$elapsed_time_difference_seconds) & measured$elapsed_time_difference_seconds > 0 &
    measured$elapsed_time_difference_seconds <= max_continuous_seconds &
    is.finite(measured$recorded_speed_from_metres_per_second) &
    is.finite(measured$recorded_speed_to_metres_per_second) &
    !measured$timer_event_within_interval
  dt <- measured$elapsed_time_difference_seconds
  measured$integrated_speed_previous_metres <- ifelse(
    measured$integration_eligible, measured$recorded_speed_from_metres_per_second * dt, NA_real_)
  measured$integrated_speed_subsequent_metres <- ifelse(
    measured$integration_eligible, measured$recorded_speed_to_metres_per_second * dt, NA_real_)
  measured$integrated_speed_trapezoidal_metres <- ifelse(
    measured$integration_eligible,
    (measured$recorded_speed_from_metres_per_second + measured$recorded_speed_to_metres_per_second) / 2 * dt,
    NA_real_)
  for (method in c("previous", "subsequent", "trapezoidal")) {
    integrated <- measured[[paste0("integrated_speed_", method, "_metres")]]
    measured[[paste0("geographic_minus_integrated_", method, "_metres")]] <-
      measured$geographic_displacement_metres - integrated
    measured[[paste0("reported_minus_integrated_", method, "_metres")]] <-
      measured$device_distance_difference_metres - integrated
  }
  measured$eligibility_reason <- ifelse(
    !is.finite(measured$elapsed_time_difference_seconds), "MISSING_ELAPSED_TIME",
    ifelse(measured$elapsed_time_difference_seconds <= 0, "NONPOSITIVE_ELAPSED_TIME",
      ifelse(measured$elapsed_time_difference_seconds > max_continuous_seconds, "LONG_INTERVAL",
        ifelse(measured$timer_event_within_interval, "TIMER_EVENT_WITHIN_INTERVAL",
          ifelse(!is.finite(measured$recorded_speed_from_metres_per_second) |
                   !is.finite(measured$recorded_speed_to_metres_per_second), "MISSING_SPEED", "ELIGIBLE")))))
  measured
}

fit_contiguous_cumulative <- function(values, eligible) {
  result <- rep(NA_real_, length(values))
  running <- 0
  for (i in seq_along(values)) {
    if (!isTRUE(eligible[[i]]) || !is.finite(values[[i]])) {
      running <- 0
      next
    }
    running <- running + values[[i]]
    result[[i]] <- running
  }
  result
}
