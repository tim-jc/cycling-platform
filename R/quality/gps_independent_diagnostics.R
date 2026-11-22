GPS_DIAGNOSTIC_CONTRACT_VERSION <- "gps-diagnostic-evidence-v1"
GPS_DIAGNOSTIC_STATES <- c(
  "POTENTIALLY_ADVERSE", "LEGITIMATE_BEHAVIOUR_CONSISTENT",
  "CONTRADICTORY_OR_AMBIGUOUS", "UNINFORMATIVE"
)

gps_diagnostic_empty <- function() {
  data.frame(
    contract_version = character(), diagnostic_family = character(),
    diagnostic_name = character(), diagnostic_version = character(),
    grain = character(), activity_id = character(),
    from_sample_index = integer(), to_sample_index = integer(),
    sequence_start_sample_index = integer(), sequence_end_sample_index = integer(),
    evidence_state = character(), applicability = character(),
    interpretation = character(), measured_characteristics = character(),
    missing_evidence = character(), contradictory_evidence = character(),
    parameter_values = character(), known_limitations = character(),
    stringsAsFactors = FALSE
  )
}

gps_diagnostic_row <- function(
  family, name, version, grain, activity_id, state, applicability,
  interpretation, measured, parameters, limitations,
  from = NA_integer_, to = NA_integer_, sequence_start = NA_integer_,
  sequence_end = NA_integer_, missing = "", contradictory = ""
) {
  if (!state %in% GPS_DIAGNOSTIC_STATES) {
    stop("Unknown GPS diagnostic evidence state: ", state, call. = FALSE)
  }
  data.frame(
    contract_version = GPS_DIAGNOSTIC_CONTRACT_VERSION,
    diagnostic_family = family, diagnostic_name = name,
    diagnostic_version = version, grain = grain,
    activity_id = as.character(activity_id),
    from_sample_index = as.integer(from), to_sample_index = as.integer(to),
    sequence_start_sample_index = as.integer(sequence_start),
    sequence_end_sample_index = as.integer(sequence_end),
    evidence_state = state, applicability = applicability,
    interpretation = interpretation, measured_characteristics = measured,
    missing_evidence = missing, contradictory_evidence = contradictory,
    parameter_values = parameters, known_limitations = limitations,
    stringsAsFactors = FALSE
  )
}

gps_diagnostic_bind <- function(rows) {
  if (!length(rows)) return(gps_diagnostic_empty())
  result <- do.call(rbind, rows)
  rownames(result) <- NULL
  result
}

gps_diagnostic_number <- function(value, digits = 6L) {
  if (!length(value) || !is.finite(value[[1L]])) return("NA")
  formatC(value[[1L]], digits = digits, format = "fg", flag = "#")
}

gps_diagnostic_parameters <- function(values) {
  paste(paste(names(values), vapply(values, gps_diagnostic_number, character(1)), sep = "="), collapse = ";")
}

validate_gps_diagnostic_segments <- function(segments) {
  required <- c(
    "activity_id", "from_sample_index", "to_sample_index",
    "elapsed_time_difference_seconds", "geographic_displacement_metres",
    "implied_geographic_speed_metres_per_second", "implied_speed_change_metres_per_second",
    "initial_bearing_degrees", "bearing_change_degrees",
    "device_distance_difference_metres", "gps_device_distance_signed_difference_metres",
    "gps_device_distance_absolute_difference_metres",
    "gps_device_distance_relative_discrepancy"
  )
  missing <- setdiff(required, names(segments))
  if (length(missing)) stop("Diagnostic segments are missing: ", paste(missing, collapse = ", "), call. = FALSE)
  invisible(TRUE)
}

gps_diagnostic_spatiotemporal <- function(
  segments, gap_seconds, short_interval_seconds, stationary_metres,
  speed_reference_metres_per_second
) {
  validate_gps_diagnostic_segments(segments)
  parameters <- c(
    gap_seconds = gap_seconds, short_interval_seconds = short_interval_seconds,
    stationary_metres = stationary_metres,
    speed_reference_metres_per_second = speed_reference_metres_per_second
  )
  if (any(!is.finite(parameters)) || any(parameters < 0)) {
    stop("Spatiotemporal research parameters must be finite and non-negative.", call. = FALSE)
  }
  rows <- lapply(seq_len(nrow(segments)), function(index) {
    segment <- segments[index, , drop = FALSE]
    elapsed <- segment$elapsed_time_difference_seconds
    displacement <- segment$geographic_displacement_metres
    speed <- segment$implied_geographic_speed_metres_per_second
    measured <- paste0(
      "elapsed_seconds=", gps_diagnostic_number(elapsed),
      ";geographic_metres=", gps_diagnostic_number(displacement),
      ";implied_speed_mps=", gps_diagnostic_number(speed)
    )
    if (!is.finite(elapsed) || !is.finite(displacement)) {
      state <- "UNINFORMATIVE"; applicability <- "REQUIRED_MEASUREMENT_UNAVAILABLE"
      interpretation <- "Joint spatiotemporal behaviour cannot be evaluated."
      missing <- "Finite elapsed time and geographic displacement are required."
    } else if (elapsed <= 0 && displacement > 0) {
      state <- "POTENTIALLY_ADVERSE"; applicability <- "ZERO_OR_REVERSED_TIME_WITH_MOVEMENT"
      interpretation <- "Recorded movement has no positive elapsed duration; connecting geometry has strong adverse temporal evidence."
      missing <- ""
    } else if (elapsed >= gap_seconds && displacement <= stationary_metres) {
      state <- "LEGITIMATE_BEHAVIOUR_CONSISTENT"; applicability <- "LONG_GAP_NEGLIGIBLE_DISPLACEMENT"
      interpretation <- "The endpoints are consistent with a stop, but the unobserved interval remains unknown."
      missing <- "Intervening movement and recording mechanism are unobserved."
    } else if (elapsed >= gap_seconds) {
      state <- "CONTRADICTORY_OR_AMBIGUOUS"; applicability <- "LONG_GAP_WITH_DISPLACEMENT"
      interpretation <- "Endpoint separation and elapsed time do not establish the intervening path or transport mode."
      missing <- "Connecting geometry and movement during the gap are unobserved."
    } else if (elapsed <= short_interval_seconds && is.finite(speed) &&
               speed >= speed_reference_metres_per_second) {
      state <- "POTENTIALLY_ADVERSE"; applicability <- "SHORT_INTERVAL_HIGH_IMPLIED_SPEED"
      interpretation <- "The connecting geometry has adverse implied-movement evidence; endpoint attribution remains unresolved."
      missing <- ""
    } else {
      state <- "LEGITIMATE_BEHAVIOUR_CONSISTENT"; applicability <- "NO_SELECTED_REFERENCE_EXCEEDED"
      interpretation <- "The selected references find ordinary joint behaviour; this is weak evidence and does not establish positional accuracy."
      missing <- ""
    }
    gps_diagnostic_row(
      "A_SPATIOTEMPORAL", "joint_spatiotemporal_discontinuity", "v1", "SEGMENT",
      segment$activity_id, state, applicability, interpretation, measured,
      gps_diagnostic_parameters(parameters),
      "Stops, ferries, suspended recording and unrecorded cycling can share similar endpoint evidence.",
      segment$from_sample_index, segment$to_sample_index, missing = missing,
      contradictory = if (state == "CONTRADICTORY_OR_AMBIGUOUS")
        "Similar endpoint evidence supports multiple incompatible movement histories." else ""
    )
  })
  gps_diagnostic_bind(rows)
}

gps_diagnostic_repetition <- function(
  observations, segments, minimum_run_observations, reported_change_reference_metres,
  following_displacement_reference_metres
) {
  required <- c("activity_id", "sample_index", "latitude", "longitude", "time_seconds", "distance_metres")
  missing_columns <- setdiff(required, names(observations))
  if (length(missing_columns)) stop("Diagnostic observations are missing: ", paste(missing_columns, collapse = ", "), call. = FALSE)
  parameters <- c(
    minimum_run_observations = minimum_run_observations,
    reported_change_reference_metres = reported_change_reference_metres,
    following_displacement_reference_metres = following_displacement_reference_metres
  )
  if (minimum_run_observations < 2L || minimum_run_observations != as.integer(minimum_run_observations) ||
      any(!is.finite(parameters)) || any(parameters < 0)) {
    stop("Repetition research parameters are invalid.", call. = FALSE)
  }
  valid <- gps_measure_coordinate_valid(observations$latitude, observations$longitude)
  same <- c(FALSE, valid[-1L] & valid[-nrow(observations)] &
    observations$latitude[-1L] == observations$latitude[-nrow(observations)] &
    observations$longitude[-1L] == observations$longitude[-nrow(observations)])
  groups <- split(seq_len(nrow(observations)), cumsum(!same))
  groups <- groups[vapply(groups, length, integer(1)) >= minimum_run_observations]
  if (!length(groups)) {
    return(gps_diagnostic_row(
      "B_REPETITION", "coordinate_repetition_run", "v1", "ACTIVITY",
      observations$activity_id[[1L]], "UNINFORMATIVE",
      "NO_RUN_AT_SELECTED_LENGTH", "No exact coordinate repetition run meets the selected descriptive length.",
      paste0("observation_count=", nrow(observations)), gps_diagnostic_parameters(parameters),
      "Absence of repetition provides no affirmative positional evidence.",
      sequence_start = min(observations$sample_index), sequence_end = max(observations$sample_index)
    ))
  }
  rows <- lapply(groups, function(indexes) {
    first <- indexes[[1L]]; last <- indexes[[length(indexes)]]
    time_change <- observations$time_seconds[[last]] - observations$time_seconds[[first]]
    reported_change <- observations$distance_metres[[last]] - observations$distance_metres[[first]]
    identical_time <- all(observations$time_seconds[indexes] == observations$time_seconds[[first]], na.rm = FALSE)
    following <- if (last < nrow(observations)) segments$geographic_displacement_metres[[last]] else NA_real_
    measured <- paste0(
      "run_observations=", length(indexes), ";elapsed_seconds=", gps_diagnostic_number(time_change),
      ";identical_timestamps=", identical_time,
      ";reported_change_metres=", gps_diagnostic_number(reported_change),
      ";following_displacement_metres=", gps_diagnostic_number(following)
    )
    if (!is.finite(time_change) || !is.finite(reported_change)) {
      state <- "UNINFORMATIVE"; applicability <- "RUN_WITH_INCOMPLETE_TIME_OR_DISTANCE"
      interpretation <- "The repetition is observed, but its temporal or reported-distance context is incomplete."
      missing <- "Finite run endpoint times and reported distances are required."
    } else if (reported_change >= reported_change_reference_metres) {
      state <- "CONTRADICTORY_OR_AMBIGUOUS"; applicability <- "REPETITION_WITH_REPORTED_MOVEMENT"
      interpretation <- "Frozen coordinates and increasing reported distance are inconsistent measurements; cause is unresolved."
      missing <- ""
    } else if (is.finite(following) && following >= following_displacement_reference_metres) {
      state <- "CONTRADICTORY_OR_AMBIGUOUS"; applicability <- "REPETITION_FOLLOWED_BY_DISPLACEMENT"
      interpretation <- "The sequence may represent stationary behaviour, duplicates, freezing or reacquisition."
      missing <- "Receiver state and physical movement are unobserved."
    } else {
      state <- "LEGITIMATE_BEHAVIOUR_CONSISTENT"; applicability <- "REPETITION_WITHOUT_SELECTED_CONTRADICTION"
      interpretation <- "The run is consistent with legitimate stationary or duplicate observations; mechanism remains unknown."
      missing <- "Recording mechanism and physical stationary duration are unknown."
    }
    gps_diagnostic_row(
      "B_REPETITION", "coordinate_repetition_run", "v1", "SEQUENCE",
      observations$activity_id[[first]], state, applicability, interpretation,
      measured, gps_diagnostic_parameters(parameters),
      "Exact repetition cannot distinguish stationary behaviour from frozen or duplicate recording.",
      sequence_start = observations$sample_index[[first]],
      sequence_end = observations$sample_index[[last]], missing = missing,
      contradictory = if (state == "CONTRADICTORY_OR_AMBIGUOUS")
        "Static coordinates conflict with reported movement or abrupt following displacement." else ""
    )
  })
  gps_diagnostic_bind(rows)
}

gps_diagnostic_speed <- function(
  segments, speed_reference_metres_per_second, speed_change_reference_metres_per_second
) {
  validate_gps_diagnostic_segments(segments)
  parameters <- c(
    speed_reference_metres_per_second = speed_reference_metres_per_second,
    speed_change_reference_metres_per_second = speed_change_reference_metres_per_second
  )
  if (any(!is.finite(parameters)) || any(parameters < 0)) stop("Speed research parameters are invalid.", call. = FALSE)
  rows <- lapply(seq_len(nrow(segments)), function(index) {
    segment <- segments[index, , drop = FALSE]
    speed <- segment$implied_geographic_speed_metres_per_second
    change <- segment$implied_speed_change_metres_per_second
    measured <- paste0("implied_speed_mps=", gps_diagnostic_number(speed), ";speed_change_mps=", gps_diagnostic_number(change))
    if (!is.finite(speed)) {
      state <- "UNINFORMATIVE"; applicability <- "IMPLIED_SPEED_UNDEFINED"
      interpretation <- "Positive elapsed time and valid endpoint geometry are required."
      missing <- "Finite displacement over positive elapsed time is unavailable."
    } else if (speed >= speed_reference_metres_per_second ||
               (is.finite(change) && abs(change) >= speed_change_reference_metres_per_second)) {
      state <- "POTENTIALLY_ADVERSE"; applicability <- "SELECTED_MOVEMENT_REFERENCE_EXCEEDED"
      interpretation <- "Recorded movement is adverse for connecting geometry; it does not identify an inaccurate endpoint."
      missing <- ""
    } else {
      state <- "LEGITIMATE_BEHAVIOUR_CONSISTENT"; applicability <- "SELECTED_MOVEMENT_REFERENCE_NOT_EXCEEDED"
      interpretation <- "Plausible implied movement is weak evidence and cannot establish absolute positional accuracy."
      missing <- ""
    }
    gps_diagnostic_row(
      "C_SPEED", "implied_movement_plausibility", "v1", "SEGMENT",
      segment$activity_id, state, applicability, interpretation, measured,
      gps_diagnostic_parameters(parameters),
      "Legitimate high-speed cycling and displaced but coherent tracks are counterexamples.",
      segment$from_sample_index, segment$to_sample_index, missing = missing,
      contradictory = if (state == "POTENTIALLY_ADVERSE")
        "Adverse connecting movement does not identify which endpoint, if either, is inaccurate." else ""
    )
  })
  gps_diagnostic_bind(rows)
}

gps_diagnostic_directional_sequence <- function(
  segments, minimum_displacement_metres, turn_reference_degrees,
  return_direction_tolerance_degrees
) {
  validate_gps_diagnostic_segments(segments)
  parameters <- c(
    minimum_displacement_metres = minimum_displacement_metres,
    turn_reference_degrees = turn_reference_degrees,
    return_direction_tolerance_degrees = return_direction_tolerance_degrees
  )
  if (any(!is.finite(parameters)) || any(parameters < 0) ||
      turn_reference_degrees > 180 || return_direction_tolerance_degrees > 180) {
    stop("Directional research parameters are invalid.", call. = FALSE)
  }
  if (nrow(segments) < 3L) {
    activity <- if (nrow(segments)) segments$activity_id[[1L]] else NA_character_
    return(gps_diagnostic_row(
      "D_DIRECTION", "paired_directional_sequence", "v1", "SEQUENCE",
      activity, "UNINFORMATIVE", "INSUFFICIENT_SEQUENCE_LENGTH",
      "Three consecutive segment bearings are required.",
      paste0("segment_count=", nrow(segments)), gps_diagnostic_parameters(parameters),
      "Short sequences cannot support paired departure-and-return interpretation.",
      missing = "Three consecutive segment bearings are unavailable."
    ))
  }
  rows <- lapply(seq_len(nrow(segments) - 2L), function(index) {
    window <- segments[index:(index + 2L), , drop = FALSE]
    bearings <- window$initial_bearing_degrees
    displacement <- window$geographic_displacement_metres
    changes <- c(
      gps_measure_absolute_bearing_change_degrees(bearings[[1L]], bearings[[2L]]),
      gps_measure_absolute_bearing_change_degrees(bearings[[2L]], bearings[[3L]])
    )
    return_difference <- gps_measure_absolute_bearing_change_degrees(bearings[[1L]], bearings[[3L]])
    measured <- paste0(
      "bearing_1=", gps_diagnostic_number(bearings[[1L]]),
      ";bearing_2=", gps_diagnostic_number(bearings[[2L]]),
      ";bearing_3=", gps_diagnostic_number(bearings[[3L]]),
      ";change_1=", gps_diagnostic_number(changes[[1L]]),
      ";change_2=", gps_diagnostic_number(changes[[2L]]),
      ";return_difference=", gps_diagnostic_number(return_difference),
      ";minimum_window_displacement=", gps_diagnostic_number(min(displacement))
    )
    eligible <- all(is.finite(bearings)) && all(is.finite(displacement)) &&
      all(displacement >= minimum_displacement_metres)
    paired <- eligible && all(changes >= turn_reference_degrees) &&
      return_difference <= return_direction_tolerance_degrees
    if (!eligible) {
      state <- "UNINFORMATIVE"; applicability <- "DIRECTION_OR_SCALE_INSUFFICIENT"
      interpretation <- "Direction is unavailable or displacement is below the selected descriptive scale."
      missing <- "Reliable direction for three sufficiently displaced segments is required."
    } else if (paired) {
      state <- "CONTRADICTORY_OR_AMBIGUOUS"; applicability <- "PAIRED_DEPARTURE_AND_DIRECTIONAL_RETURN"
      interpretation <- "The sequence departs and returns directionally; route geometry and geographic realignment remain unresolved."
      missing <- "Road geometry and absolute positional reference are unavailable."
    } else if (any(changes >= turn_reference_degrees)) {
      state <- "CONTRADICTORY_OR_AMBIGUOUS"; applicability <- "LARGE_DIRECTIONAL_CHANGE"
      interpretation <- "A large directional change is observable but may be legitimate route geometry."
      missing <- "Road geometry and intended route are unavailable."
    } else {
      state <- "LEGITIMATE_BEHAVIOUR_CONSISTENT"; applicability <- "DIRECTIONALLY_COHERENT_AT_SELECTED_SCALE"
      interpretation <- "Directional coherence is weak supporting evidence and can coexist with sustained geographic displacement."
      missing <- ""
    }
    gps_diagnostic_row(
      "D_DIRECTION", "paired_directional_sequence", "v1", "SEQUENCE",
      window$activity_id[[1L]], state, applicability, interpretation, measured,
      gps_diagnostic_parameters(parameters),
      "Hairpins, roundabouts, junctions and legitimate deviations can produce the same pattern.",
      sequence_start = window$from_sample_index[[1L]],
      sequence_end = window$to_sample_index[[3L]], missing = missing,
      contradictory = if (state == "CONTRADICTORY_OR_AMBIGUOUS")
        "The same directional sequence may be legitimate route geometry or positional excursion." else ""
    )
  })
  gps_diagnostic_bind(rows)
}

gps_diagnostic_distance_consistency <- function(
  segments, absolute_reference_metres, relative_reference,
  stagnation_displacement_reference_metres
) {
  validate_gps_diagnostic_segments(segments)
  parameters <- c(
    absolute_reference_metres = absolute_reference_metres,
    relative_reference = relative_reference,
    stagnation_displacement_reference_metres = stagnation_displacement_reference_metres
  )
  if (any(!is.finite(parameters)) || any(parameters < 0)) stop("Distance-consistency research parameters are invalid.", call. = FALSE)
  rows <- lapply(seq_len(nrow(segments)), function(index) {
    segment <- segments[index, , drop = FALSE]
    geographic <- segment$geographic_displacement_metres
    reported <- segment$device_distance_difference_metres
    signed <- segment$gps_device_distance_signed_difference_metres
    absolute <- segment$gps_device_distance_absolute_difference_metres
    relative <- segment$gps_device_distance_relative_discrepancy
    measured <- paste0(
      "geographic_metres=", gps_diagnostic_number(geographic),
      ";reported_metres=", gps_diagnostic_number(reported),
      ";signed_discrepancy_metres=", gps_diagnostic_number(signed),
      ";absolute_discrepancy_metres=", gps_diagnostic_number(absolute),
      ";relative_discrepancy=", gps_diagnostic_number(relative)
    )
    if (!all(is.finite(c(geographic, reported, signed, absolute, relative)))) {
      state <- "UNINFORMATIVE"; applicability <- "DISTANCE_COMPARISON_UNAVAILABLE"
      interpretation <- "Both geographic and reported distance evidence are required."
      missing <- "One or more distance-consistency measurements are unavailable."
    } else if (reported == 0 && geographic >= stagnation_displacement_reference_metres) {
      state <- "POTENTIALLY_ADVERSE"; applicability <- "REPORTED_DISTANCE_STAGNATION_WITH_GEOGRAPHIC_MOVEMENT"
      interpretation <- "The measurements are inconsistent; neither identifies the cause or positional truth."
      missing <- "Independent distance provenance is unavailable."
    } else if (absolute >= absolute_reference_metres || relative >= relative_reference) {
      state <- "CONTRADICTORY_OR_AMBIGUOUS"; applicability <- "SELECTED_DISCREPANCY_REFERENCE_EXCEEDED"
      interpretation <- "Local distance measurements disagree, but the disagreement is not an independent positional verdict."
      missing <- "Independent distance provenance is unavailable."
    } else {
      state <- "LEGITIMATE_BEHAVIOUR_CONSISTENT"; applicability <- "LOCAL_DISTANCE_AGREEMENT"
      interpretation <- "Local measurement agreement is consistency evidence, not proof of positional accuracy."
      missing <- ""
    }
    gps_diagnostic_row(
      "E_DISTANCE_CONSISTENCY", "local_distance_consistency", "v1", "SEGMENT",
      segment$activity_id, state, applicability, interpretation, measured,
      gps_diagnostic_parameters(parameters),
      "Reported distance may derive from GPS or filtering and is not assumed independent.",
      segment$from_sample_index, segment$to_sample_index, missing = missing,
      contradictory = if (state %in% c("POTENTIALLY_ADVERSE", "CONTRADICTORY_OR_AMBIGUOUS"))
        "Measurement disagreement does not establish which measurement better represents movement." else ""
    )
  })
  gps_diagnostic_bind(rows)
}

gps_independent_diagnostics <- function(measured, parameters) {
  required <- c("spatiotemporal", "repetition", "speed", "direction", "distance")
  missing <- setdiff(required, names(parameters))
  if (length(missing)) stop("Diagnostic parameter families are missing: ", paste(missing, collapse = ", "), call. = FALSE)
  gps_diagnostic_bind(list(
    do.call(gps_diagnostic_spatiotemporal, c(list(measured$segments), parameters$spatiotemporal)),
    do.call(gps_diagnostic_repetition, c(list(measured$observations, measured$segments), parameters$repetition)),
    do.call(gps_diagnostic_speed, c(list(measured$segments), parameters$speed)),
    do.call(gps_diagnostic_directional_sequence, c(list(measured$segments), parameters$direction)),
    do.call(gps_diagnostic_distance_consistency, c(list(measured$segments), parameters$distance))
  ))
}
