GPS_MEASUREMENT_FOUNDATION_VERSION <- "gps-measurement-foundation-v1"

gps_measure_coordinate_valid <- function(latitude, longitude) {
  is.finite(latitude) & is.finite(longitude) &
    latitude >= -90 & latitude <= 90 &
    longitude >= -180 & longitude <= 180
}

gps_measure_haversine_metres <- function(
  latitude_from, longitude_from, latitude_to, longitude_to
) {
  earth_radius_metres <- 6371008.8
  radians <- pi / 180
  latitude_from_radians <- latitude_from * radians
  latitude_to_radians <- latitude_to * radians
  latitude_delta <- (latitude_to - latitude_from) * radians
  longitude_delta <- (longitude_to - longitude_from) * radians
  haversine <- sin(latitude_delta / 2)^2 +
    cos(latitude_from_radians) * cos(latitude_to_radians) *
      sin(longitude_delta / 2)^2
  haversine <- pmin(1, pmax(0, haversine))
  2 * earth_radius_metres * atan2(sqrt(haversine), sqrt(1 - haversine))
}

gps_measure_initial_bearing_degrees <- function(
  latitude_from, longitude_from, latitude_to, longitude_to
) {
  valid <- gps_measure_coordinate_valid(latitude_from, longitude_from) &
    gps_measure_coordinate_valid(latitude_to, longitude_to)
  result <- rep(NA_real_, length(latitude_from))
  if (!any(valid)) return(result)
  radians <- pi / 180
  latitude_from_radians <- latitude_from[valid] * radians
  latitude_to_radians <- latitude_to[valid] * radians
  longitude_delta <- (longitude_to[valid] - longitude_from[valid]) * radians
  y <- sin(longitude_delta) * cos(latitude_to_radians)
  x <- cos(latitude_from_radians) * sin(latitude_to_radians) -
    sin(latitude_from_radians) * cos(latitude_to_radians) * cos(longitude_delta)
  result[valid] <- (atan2(y, x) / radians + 360) %% 360
  coincident <- valid & latitude_from == latitude_to & longitude_from == longitude_to
  result[coincident] <- NA_real_
  result
}

gps_measure_absolute_bearing_change_degrees <- function(inbound, outbound) {
  change <- abs(outbound - inbound) %% 360
  pmin(change, 360 - change)
}

gps_measure_strict_cumulative <- function(values) {
  result <- rep(NA_real_, length(values))
  if (!length(values)) return(result)
  total <- 0
  complete <- TRUE
  for (index in seq_along(values)) {
    if (!is.finite(values[[index]])) complete <- FALSE
    if (complete) {
      total <- total + values[[index]]
      result[[index]] <- total
    }
  }
  result
}

gps_measure_required_columns <- function() {
  c("activity_id", "sample_index", "latitude", "longitude", "time_seconds", "distance_metres")
}

validate_gps_measurement_input <- function(samples) {
  missing <- setdiff(gps_measure_required_columns(), names(samples))
  if (length(missing)) {
    stop("GPS measurement samples are missing: ", paste(missing, collapse = ", "), call. = FALSE)
  }
  numeric <- setdiff(gps_measure_required_columns(), "activity_id")
  if (any(!vapply(samples[numeric], is.numeric, logical(1)))) {
    stop("GPS measurement indexes and values must be numeric.", call. = FALSE)
  }
  if (nrow(samples)) {
    activity <- unique(as.character(samples$activity_id))
    if (length(activity) != 1L || is.na(activity) || !nzchar(activity)) {
      stop("GPS measurement samples must describe one non-missing activity.", call. = FALSE)
    }
  }
  invisible(TRUE)
}

empty_gps_measurement_segments <- function() {
  data.frame(
    activity_id = character(), from_sample_index = integer(), to_sample_index = integer(),
    from_latitude = numeric(), from_longitude = numeric(),
    to_latitude = numeric(), to_longitude = numeric(),
    from_coordinate_valid = logical(), to_coordinate_valid = logical(),
    elapsed_time_difference_seconds = numeric(), temporal_status = character(),
    repeated_timestamp = logical(), geographic_displacement_metres = numeric(),
    repeated_coordinate = logical(), stationary_recorded_position = logical(),
    implied_geographic_speed_metres_per_second = numeric(),
    implied_speed_change_metres_per_second = numeric(),
    initial_bearing_degrees = numeric(), bearing_change_degrees = numeric(),
    device_distance_difference_metres = numeric(), reported_distance_status = character(),
    gps_device_distance_signed_difference_metres = numeric(),
    gps_device_distance_absolute_difference_metres = numeric(),
    gps_device_distance_relative_discrepancy = numeric(),
    cumulative_signed_distance_discrepancy_metres = numeric(),
    source_row_from = integer(), source_row_to = integer(),
    stringsAsFactors = FALSE
  )
}

measure_gps_track <- function(samples) {
  validate_gps_measurement_input(samples)
  observation_count <- nrow(samples)
  coordinate_valid <- gps_measure_coordinate_valid(samples$latitude, samples$longitude)
  observations <- data.frame(
    activity_id = as.character(samples$activity_id),
    sample_index = as.integer(samples$sample_index),
    source_row = seq_len(observation_count),
    latitude = as.numeric(samples$latitude), longitude = as.numeric(samples$longitude),
    time_seconds = as.numeric(samples$time_seconds),
    distance_metres = as.numeric(samples$distance_metres),
    coordinate_valid = coordinate_valid,
    activity_start = seq_len(observation_count) == 1L,
    activity_termination = seq_len(observation_count) == observation_count,
    stringsAsFactors = FALSE
  )
  if (observation_count < 2L) {
    return(list(
      version = GPS_MEASUREMENT_FOUNDATION_VERSION,
      observations = observations,
      segments = empty_gps_measurement_segments()
    ))
  }

  from <- seq_len(observation_count - 1L)
  to <- from + 1L
  elapsed_raw <- samples$time_seconds[to] - samples$time_seconds[from]
  elapsed <- ifelse(is.finite(elapsed_raw), elapsed_raw, NA_real_)
  temporal_status <- ifelse(
    !is.finite(elapsed_raw), "MISSING_OR_NONFINITE",
    ifelse(elapsed_raw < 0, "DECREASING", ifelse(elapsed_raw == 0, "ZERO", "POSITIVE"))
  )
  reported_raw <- samples$distance_metres[to] - samples$distance_metres[from]
  reported <- ifelse(is.finite(reported_raw), reported_raw, NA_real_)
  reported_status <- ifelse(
    !is.finite(reported_raw), "MISSING_OR_NONFINITE",
    ifelse(reported_raw < 0, "DECREASING", ifelse(reported_raw == 0, "ZERO", "POSITIVE"))
  )
  valid_endpoints <- coordinate_valid[from] & coordinate_valid[to]
  displacement <- rep(NA_real_, length(from))
  displacement[valid_endpoints] <- gps_measure_haversine_metres(
    samples$latitude[from][valid_endpoints], samples$longitude[from][valid_endpoints],
    samples$latitude[to][valid_endpoints], samples$longitude[to][valid_endpoints]
  )
  repeated_coordinate <- is.finite(displacement) & displacement == 0
  speed <- rep(NA_real_, length(from))
  speed_eligible <- is.finite(displacement) & is.finite(elapsed) & elapsed > 0
  speed[speed_eligible] <- displacement[speed_eligible] / elapsed[speed_eligible]
  speed_change <- c(NA_real_, diff(speed))
  speed_change[!is.finite(speed_change)] <- NA_real_
  bearing <- gps_measure_initial_bearing_degrees(
    samples$latitude[from], samples$longitude[from],
    samples$latitude[to], samples$longitude[to]
  )
  bearing[!is.finite(displacement) | displacement == 0] <- NA_real_
  bearing_change <- c(
    NA_real_,
    gps_measure_absolute_bearing_change_degrees(
      bearing[-length(bearing)], bearing[-1L]
    )
  )
  discrepancy <- rep(NA_real_, length(from))
  discrepancy_eligible <- is.finite(displacement) & is.finite(reported)
  discrepancy[discrepancy_eligible] <- displacement[discrepancy_eligible] - reported[discrepancy_eligible]
  absolute_discrepancy <- abs(discrepancy)
  denominator <- pmax(abs(displacement), abs(reported))
  relative_discrepancy <- rep(NA_real_, length(from))
  zero_denominator <- discrepancy_eligible & denominator <= 1e-9
  relative_discrepancy[zero_denominator] <- 0
  relative_eligible <- discrepancy_eligible & !zero_denominator
  relative_discrepancy[relative_eligible] <- absolute_discrepancy[relative_eligible] / denominator[relative_eligible]

  segments <- data.frame(
    activity_id = as.character(samples$activity_id[from]),
    from_sample_index = as.integer(samples$sample_index[from]),
    to_sample_index = as.integer(samples$sample_index[to]),
    from_latitude = as.numeric(samples$latitude[from]),
    from_longitude = as.numeric(samples$longitude[from]),
    to_latitude = as.numeric(samples$latitude[to]),
    to_longitude = as.numeric(samples$longitude[to]),
    from_coordinate_valid = coordinate_valid[from], to_coordinate_valid = coordinate_valid[to],
    elapsed_time_difference_seconds = elapsed, temporal_status = temporal_status,
    repeated_timestamp = temporal_status == "ZERO",
    geographic_displacement_metres = displacement,
    repeated_coordinate = repeated_coordinate,
    stationary_recorded_position = repeated_coordinate & temporal_status == "POSITIVE",
    implied_geographic_speed_metres_per_second = speed,
    implied_speed_change_metres_per_second = speed_change,
    initial_bearing_degrees = bearing, bearing_change_degrees = bearing_change,
    device_distance_difference_metres = reported, reported_distance_status = reported_status,
    gps_device_distance_signed_difference_metres = discrepancy,
    gps_device_distance_absolute_difference_metres = absolute_discrepancy,
    gps_device_distance_relative_discrepancy = relative_discrepancy,
    cumulative_signed_distance_discrepancy_metres = gps_measure_strict_cumulative(discrepancy),
    source_row_from = from, source_row_to = to,
    stringsAsFactors = FALSE
  )
  list(version = GPS_MEASUREMENT_FOUNDATION_VERSION, observations = observations, segments = segments)
}
