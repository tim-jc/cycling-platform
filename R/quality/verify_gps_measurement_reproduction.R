gps_measurement_evidence_directories <- function(root) {
  paths <- list.dirs(root, recursive = FALSE, full.names = TRUE)
  paths[file.exists(file.path(paths, "reference_window_observations.csv")) &
    file.exists(file.path(paths, "descriptive_segments.csv"))]
}

gps_measurement_compare_evidence_directory <- function(path, tolerance = 1e-8) {
  observations <- utils::read.csv(
    file.path(path, "reference_window_observations.csv"),
    colClasses = c(activity_id = "character"), check.names = FALSE
  )
  accepted <- utils::read.csv(
    file.path(path, "descriptive_segments.csv"),
    colClasses = c(activity_id = "character"), check.names = FALSE
  )
  measured <- measure_gps_track(observations)$segments
  keys <- c("from_sample_index", "to_sample_index")
  value_columns <- c(
    "elapsed_time_difference_seconds", "geographic_displacement_metres",
    "implied_geographic_speed_metres_per_second", "device_distance_difference_metres",
    "gps_device_distance_signed_difference_metres",
    "gps_device_distance_absolute_difference_metres",
    "gps_device_distance_relative_discrepancy", "initial_bearing_degrees",
    "bearing_change_degrees", "repeated_coordinate", "repeated_timestamp"
  )
  if (nrow(measured) != nrow(accepted) || !identical(measured[keys], accepted[keys])) {
    stop("Evidence alignment differs in ", path, call. = FALSE)
  }
  differences <- vapply(value_columns, function(column) {
    actual <- measured[[column]]
    expected <- accepted[[column]]
    if (is.logical(actual)) return(if (identical(actual, expected)) 0 else Inf)
    missing_match <- is.na(actual) == is.na(expected)
    if (!all(missing_match)) return(Inf)
    comparable <- !is.na(actual)
    if (!any(comparable)) return(0)
    max(abs(actual[comparable] - expected[comparable]))
  }, numeric(1))
  data.frame(
    request_id = basename(path), observation_count = nrow(observations),
    segment_count = nrow(accepted), maximum_absolute_difference = max(differences),
    tolerance = tolerance,
    status = if (all(differences <= tolerance)) "REPRODUCED" else "DIFFERS",
    stringsAsFactors = FALSE
  )
}

gps_measurement_finding_class <- function(method, reproduced_value) {
  if (is.na(reproduced_value)) return("CONTEXTUAL_OWNER_ASSESSMENT")
  if (grepl(
    "^(Direct value|Segment .*coordinate-derived|Coordinate-derived segment|Recorded elapsed|Source cumulative-distance difference|Geographic minus reported distance)",
    method
  )) return("DIRECT_CONSOLIDATED_MEASUREMENT")
  "RESEARCH_SPECIFIC_SUMMARISATION"
}

verify_gps_measurement_reproduction <- function(
  stage2c_root, supplementary_root, accepted_package_root, tolerance = 1e-8
) {
  directories <- c(
    gps_measurement_evidence_directories(stage2c_root),
    gps_measurement_evidence_directories(supplementary_root)
  )
  evidence <- do.call(rbind, lapply(
    directories, gps_measurement_compare_evidence_directory, tolerance = tolerance
  ))
  regenerated <- rbind(
    build_stage2ca_quantitative_verification(stage2c_root),
    build_stage2ca_supplementary_quantitative_verification(supplementary_root)
  )
  accepted <- utils::read.csv(
    file.path(accepted_package_root, "quantitative_verification.csv"),
    colClasses = "character", check.names = FALSE
  )
  keys <- c("activity_id", "request_id", "claim")
  regenerated$key <- do.call(paste, c(regenerated[keys], sep = "\r"))
  accepted$key <- do.call(paste, c(accepted[keys], sep = "\r"))
  if (anyDuplicated(regenerated$key) || anyDuplicated(accepted$key) ||
      !setequal(regenerated$key, accepted$key)) {
    stop("Accepted and regenerated quantitative finding keys differ.", call. = FALSE)
  }
  regenerated <- regenerated[match(accepted$key, regenerated$key), , drop = FALSE]
  expected_numeric <- suppressWarnings(as.numeric(accepted$recomputed_value))
  reproduced_numeric <- suppressWarnings(as.numeric(regenerated$recomputed_value))
  difference <- abs(expected_numeric - reproduced_numeric)
  both_missing <- is.na(expected_numeric) & is.na(reproduced_numeric)
  values_match <- both_missing | (!is.na(difference) & difference <= tolerance)
  statuses_match <- accepted$verification_status == regenerated$verification_status
  findings <- data.frame(
    activity_id = accepted$activity_id, request_id = accepted$request_id,
    claim = accepted$claim, expected_value = expected_numeric,
    reproduced_value = reproduced_numeric, numerical_difference = difference,
    tolerance = tolerance,
    reproduction_status = ifelse(values_match & statuses_match, "REPRODUCED", "DIFFERS"),
    measurement_dependency = mapply(
      gps_measurement_finding_class, regenerated$method, reproduced_numeric,
      USE.NAMES = FALSE
    ),
    stringsAsFactors = FALSE
  )
  list(evidence = evidence, findings = findings)
}
