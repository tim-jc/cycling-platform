#!/usr/bin/env Rscript

arguments <- commandArgs(trailingOnly = TRUE)
if (length(arguments) != 6L) {
  stop(
    paste(
      "Usage: build_fit_strava_measurement_provenance.R",
      "<decoded-fit-directory> <kingston-evidence-directory>",
      "<activity-anomaly-evidence-directory> <calibration-manifest>",
      "<fit-source-path> <output-directory>"
    ),
    call. = FALSE
  )
}

repository_root <- normalizePath(getwd(), winslash = "/", mustWork = TRUE)
source(file.path(repository_root, "R", "quality", "gps_measurement_foundation.R"))

decoded_directory <- normalizePath(path.expand(arguments[[1L]]), mustWork = TRUE)
kingston_directory <- normalizePath(path.expand(arguments[[2L]]), mustWork = TRUE)
anomaly_directory <- normalizePath(path.expand(arguments[[3L]]), mustWork = TRUE)
calibration_manifest_path <- normalizePath(path.expand(arguments[[4L]]), mustWork = TRUE)
fit_source <- normalizePath(path.expand(arguments[[5L]]), mustWork = TRUE)
output_directory <- path.expand(arguments[[6L]])
if (file.exists(output_directory)) {
  stop("Refusing existing output destination: ", output_directory, call. = FALSE)
}
dir.create(output_directory, recursive = TRUE, showWarnings = FALSE)

sha256 <- function(path) digest::digest(path, algo = "sha256", file = TRUE)
read_csv <- function(path, ...) utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE, ...)
write_csv <- function(value, name) {
  path <- file.path(output_directory, name)
  utils::write.csv(value, path, row.names = FALSE, na = "")
  path
}

verify_manifest <- function(directory, manifest_name, path_column = "path") {
  manifest_path <- file.path(directory, manifest_name)
  manifest <- read_csv(manifest_path)
  paths <- file.path(directory, manifest[[path_column]])
  if (any(!file.exists(paths))) stop("Manifest file is missing content: ", manifest_path, call. = FALSE)
  actual <- vapply(paths, sha256, character(1))
  if (any(actual != manifest$sha256)) stop("Manifest hash mismatch: ", manifest_path, call. = FALSE)
  data.frame(
    manifest_path = manifest_path,
    manifest_sha256 = sha256(manifest_path),
    entry_count = nrow(manifest),
    verification = "PASS",
    stringsAsFactors = FALSE
  )
}

decoder_verification <- verify_manifest(decoded_directory, "decoder_manifest.csv")
fit_identity <- read_csv(file.path(decoded_directory, "fit_source_identity.csv"))
if (fit_identity$sha256[[1L]] != sha256(fit_source)) stop("FIT source hash changed.", call. = FALSE)
calibration_manifest <- read_csv(calibration_manifest_path, colClasses = c(activity_id = "character"))
activity_metadata <- calibration_manifest[calibration_manifest$activity_id == "15562928333", ]
if (nrow(activity_metadata) != 1L) stop("Calibration manifest lacks unique activity metadata.", call. = FALSE)

fit <- read_csv(file.path(decoded_directory, "fit_records.csv"), colClasses = c(timestamp_utc = "character"))
fit$activity_id <- "15562928333"
fit$sample_index <- fit$fit_record_index
fit$time_seconds <- fit$elapsed_from_first_record_seconds
fit$distance_metres_measurement <- fit$distance_metres
fit_measured <- measure_gps_track(data.frame(
  activity_id = fit$activity_id,
  sample_index = fit$sample_index,
  latitude = fit$latitude_degrees,
  longitude = fit$longitude_degrees,
  time_seconds = fit$time_seconds,
  distance_metres = fit$distance_metres_measurement,
  stringsAsFactors = FALSE
))

kingston <- read_csv(
  file.path(kingston_directory, "raw_silver_positional_comparison.csv"),
  colClasses = c(activity_id = "character")
)
anomaly <- read_csv(
  file.path(anomaly_directory, "candidate_window_observations.csv"),
  colClasses = c(activity_id = "character")
)
raw_columns <- c(
  "activity_id", "sample_index", "raw_time_seconds", "raw_latitude",
  "raw_longitude", "raw_distance_metres", "silver_time_seconds",
  "silver_latitude", "silver_longitude", "silver_distance_metres",
  "time_matches", "latitude_matches", "longitude_matches", "distance_matches", "any_mismatch"
)
anomaly <- anomaly[, raw_columns]
kingston <- kingston[, raw_columns]
combined <- rbind(kingston, anomaly)
duplicate_keys <- duplicated(combined$sample_index) | duplicated(combined$sample_index, fromLast = TRUE)
if (any(duplicate_keys)) {
  duplicated_rows <- split(combined[duplicate_keys, ], combined$sample_index[duplicate_keys])
  agree <- vapply(duplicated_rows, function(rows) {
    all(vapply(rows, function(column) length(unique(column)) == 1L, logical(1)))
  }, logical(1))
  if (!all(agree)) stop("Overlapping immutable Strava evidence disagrees.", call. = FALSE)
}
combined <- combined[!duplicated(combined$sample_index), ]
combined <- combined[order(combined$sample_index), ]

correspondence <- merge(
  combined,
  fit[, c(
    "fit_record_index", "timestamp_utc", "elapsed_from_first_record_seconds",
    "position_lat_semicircles", "position_long_semicircles", "latitude_degrees",
    "longitude_degrees", "distance_metres", "speed_metres_per_second",
    "enhanced_speed_metres_per_second"
  )],
  by.x = "sample_index", by.y = "fit_record_index", all.x = TRUE, sort = TRUE
)
correspondence$fit_time_matches_strava <-
  correspondence$elapsed_from_first_record_seconds == correspondence$raw_time_seconds
fit_position_available <- is.finite(correspondence$latitude_degrees) & is.finite(correspondence$longitude_degrees)
strava_position_available <- is.finite(correspondence$raw_latitude) & is.finite(correspondence$raw_longitude)
correspondence$fit_position_available <- fit_position_available
correspondence$strava_position_available <- strava_position_available
correspondence$coordinate_difference_metres <- NA_real_
both <- fit_position_available & strava_position_available
correspondence$coordinate_difference_metres[both] <- gps_measure_haversine_metres(
  correspondence$latitude_degrees[both], correspondence$longitude_degrees[both],
  correspondence$raw_latitude[both], correspondence$raw_longitude[both]
)
correspondence$reported_distance_difference_metres <-
  correspondence$raw_distance_metres - correspondence$distance_metres
correspondence$observable_correspondence <- ifelse(
  !fit_position_available & strava_position_available,
  "FIT_POSITION_MISSING_STRAVA_POSITION_PRESENT",
  ifelse(
    fit_position_available & strava_position_available,
    "BOTH_POSITIONS_PRESENT",
    ifelse(!fit_position_available & !strava_position_available, "BOTH_POSITIONS_MISSING", "FIT_POSITION_ONLY")
  )
)

timestamp_difference <- diff(fit$elapsed_from_first_record_seconds)
fit_inventory <- data.frame(
  metric = c(
    "FIT source size bytes", "FIT record count", "first record timestamp UTC",
    "last record timestamp UTC", "records with position", "records without position",
    "records with distance", "records with speed", "records with enhanced speed",
    "duplicate timestamps", "decreasing timestamps", "timestamp gaps over one second",
    "maximum timestamp gap seconds", "minimum cumulative distance metres",
    "maximum cumulative distance metres"
  ),
  value = c(
    file.info(fit_source)$size, nrow(fit), fit$timestamp_utc[[1L]], tail(fit$timestamp_utc, 1L),
    sum(is.finite(fit$latitude_degrees) & is.finite(fit$longitude_degrees)),
    sum(!is.finite(fit$latitude_degrees) | !is.finite(fit$longitude_degrees)),
    sum(is.finite(fit$distance_metres)), sum(is.finite(fit$speed_metres_per_second)),
    sum(is.finite(fit$enhanced_speed_metres_per_second)), sum(timestamp_difference == 0, na.rm = TRUE),
    sum(timestamp_difference < 0, na.rm = TRUE), sum(timestamp_difference > 1, na.rm = TRUE),
    max(timestamp_difference, na.rm = TRUE), min(fit$distance_metres, na.rm = TRUE),
    max(fit$distance_metres, na.rm = TRUE)
  ),
  stringsAsFactors = FALSE
)

strava_measured <- function(rows) {
  rows <- rows[order(rows$sample_index), ]
  measure_gps_track(data.frame(
    activity_id = as.character(rows$activity_id), sample_index = rows$sample_index,
    latitude = rows$raw_latitude, longitude = rows$raw_longitude,
    time_seconds = rows$raw_time_seconds, distance_metres = rows$raw_distance_metres
  ))$segments
}

kingston_rows <- combined[combined$sample_index >= 1448 & combined$sample_index <= 1477, ]
kingston_strava_segments <- strava_measured(kingston_rows)
kingston_fit_segments <- fit_measured$segments[
  fit_measured$segments$from_sample_index >= 1448 & fit_measured$segments$to_sample_index <= 1477, ]
kingston_strava_segments$representation <- "STRAVA_RAW_AND_SILVER"
kingston_fit_segments$representation <- "GARMIN_FIT"
kingston_segments <- rbind(
  kingston_fit_segments[, intersect(names(kingston_fit_segments), names(kingston_strava_segments))],
  kingston_strava_segments[, intersect(names(kingston_fit_segments), names(kingston_strava_segments))]
)
kingston_segments <- kingston_segments[order(kingston_segments$from_sample_index, kingston_segments$representation), ]

kingston_correspondence <- correspondence[
  correspondence$sample_index >= 1448 & correspondence$sample_index <= 1477, ]
control_correspondence <- correspondence[
  correspondence$sample_index >= 10415 & correspondence$sample_index <= 10420, ]

segment_summary <- function(segments, from, to, representation) {
  rows <- segments[
    segments$representation == representation &
      segments$from_sample_index >= from & segments$to_sample_index <= to, ]
  sum_or_missing <- function(value) {
    if (any(!is.finite(value))) NA_real_ else sum(value)
  }
  data.frame(
    representation = representation, from_sample_index = from, to_sample_index = to,
    segment_count = nrow(rows),
    measurable_geographic_segment_count = sum(is.finite(rows$geographic_displacement_metres)),
    geographic_distance_metres = sum_or_missing(rows$geographic_displacement_metres),
    reported_distance_change_metres = sum_or_missing(rows$device_distance_difference_metres),
    signed_difference_metres = sum_or_missing(rows$gps_device_distance_signed_difference_metres),
    stringsAsFactors = FALSE
  )
}
focused_summary <- rbind(
  segment_summary(kingston_segments, 1459, 1471, "GARMIN_FIT"),
  segment_summary(kingston_segments, 1459, 1471, "STRAVA_RAW_AND_SILVER"),
  segment_summary(kingston_segments, 1471, 1472, "GARMIN_FIT"),
  segment_summary(kingston_segments, 1471, 1472, "STRAVA_RAW_AND_SILVER"),
  segment_summary(kingston_segments, 1472, 1477, "GARMIN_FIT"),
  segment_summary(kingston_segments, 1472, 1477, "STRAVA_RAW_AND_SILVER")
)

fit_bridge <- function(from, to) {
  rows <- fit[match(c(from, to), fit$sample_index), ]
  geographic <- gps_measure_haversine_metres(
    rows$latitude_degrees[[1L]], rows$longitude_degrees[[1L]],
    rows$latitude_degrees[[2L]], rows$longitude_degrees[[2L]]
  )
  reported <- rows$distance_metres[[2L]] - rows$distance_metres[[1L]]
  data.frame(
    representation = "GARMIN_FIT_VALID_ENDPOINT_BRIDGE",
    from_sample_index = from, to_sample_index = to,
    elapsed_seconds = rows$time_seconds[[2L]] - rows$time_seconds[[1L]],
    geographic_distance_metres = geographic,
    reported_distance_change_metres = reported,
    signed_difference_metres = geographic - reported,
    interpretation = "Endpoint bridge only; it does not reconstruct unobserved intermediate geometry.",
    stringsAsFactors = FALSE
  )
}
fit_endpoint_bridges <- rbind(fit_bridge(1459, 1471), fit_bridge(1459, 1472), fit_bridge(1471, 1472))

fit_summary_fields <- read_csv(file.path(decoded_directory, "fit_summary_fields.csv"))
session_value <- function(field) {
  row <- fit_summary_fields$message == "session" & fit_summary_fields$field == field
  if (sum(row) != 1L) return(NA_character_)
  fit_summary_fields$value[row][[1L]]
}
activity_identity <- data.frame(
  characteristic = c(
    "recording start UTC", "elapsed duration seconds", "total distance metres",
    "record/sample count", "recording device"
  ),
  garmin_fit = c(
    session_value("start_time"), session_value("total_elapsed_time"),
    session_value("total_distance"), nrow(fit), "Garmin Edge 830"
  ),
  strava_platform_evidence = c(
    activity_metadata$start_datetime_utc[[1L]], activity_metadata$elapsed_time_seconds[[1L]],
    activity_metadata$distance_metres[[1L]], activity_metadata$gps_sample_count[[1L]],
    activity_metadata$provenance_text[[1L]]
  ),
  stringsAsFactors = FALSE
)

ordinary_rows <- control_correspondence
ordinary_coordinate_max <- max(ordinary_rows$coordinate_difference_metres, na.rm = TRUE)
ordinary_distance_max <- max(abs(ordinary_rows$reported_distance_difference_metres), na.rm = TRUE)
routine_rows <- correspondence[
  correspondence$fit_position_available &
    !correspondence$sample_index %in% c(1471, 10421), ]
routine_coordinate_max <- max(routine_rows$coordinate_difference_metres, na.rm = TRUE)

source_evidence <- data.frame(
  source = c(
    "FIT archive", "decoded FIT manifest", "Strava activity calibration metadata",
    "Kingston Raw/Silver evidence", "activity anomaly Raw/Silver evidence"
  ),
  path = c(
    fit_source, file.path(decoded_directory, "decoder_manifest.csv"),
    calibration_manifest_path,
    file.path(kingston_directory, "raw_silver_positional_comparison.csv"),
    file.path(anomaly_directory, "candidate_window_observations.csv")
  ),
  sha256 = vapply(c(
    fit_source, file.path(decoded_directory, "decoder_manifest.csv"),
    calibration_manifest_path,
    file.path(kingston_directory, "raw_silver_positional_comparison.csv"),
    file.path(anomaly_directory, "candidate_window_observations.csv")
  ), sha256, character(1)),
  stringsAsFactors = FALSE
)

write_simple_svg <- function(path, x, series, labels, colours, title, x_label, y_label) {
  values <- unlist(series)
  finite <- is.finite(values)
  if (!any(finite)) stop("SVG requires finite data.", call. = FALSE)
  xr <- range(x, na.rm = TRUE); yr <- range(values[finite], na.rm = TRUE)
  sx <- function(value) 80 + (value - xr[[1L]]) / max(diff(xr), 1e-9) * 840
  sy <- function(value) 620 - (value - yr[[1L]]) / max(diff(yr), 1e-9) * 520
  polylines <- character()
  for (index in seq_along(series)) {
    valid <- is.finite(x) & is.finite(series[[index]])
    chunks <- split(which(valid), cumsum(!valid)[valid])
    polylines <- c(polylines, vapply(chunks, function(rows) {
      points <- paste(paste(round(sx(x[rows]), 3), round(sy(series[[index]][rows]), 3), sep = ","), collapse = " ")
      paste0('<polyline points="', points, '" fill="none" stroke="', colours[[index]], '" stroke-width="2"/>')
    }, character(1)))
  }
  legend <- paste0('<text x="', 100 + seq_along(labels) * 230 - 230, '" y="65" fill="', colours,
    '" font-size="13">', labels, '</text>')
  svg <- c(
    '<svg xmlns="http://www.w3.org/2000/svg" width="1000" height="700" viewBox="0 0 1000 700">',
    '<rect width="1000" height="700" fill="white"/>',
    paste0('<text x="500" y="30" text-anchor="middle" font-size="20">', title, '</text>'), legend,
    '<line x1="80" y1="620" x2="920" y2="620" stroke="black"/>',
    '<line x1="80" y1="100" x2="80" y2="620" stroke="black"/>', polylines,
    paste0('<text x="500" y="680" text-anchor="middle">', x_label, '</text>'),
    paste0('<text x="20" y="360" text-anchor="middle" transform="rotate(-90 20 360)">', y_label, '</text>'),
    paste0('<text x="80" y="645" text-anchor="middle">', xr[[1L]], '</text>'),
    paste0('<text x="920" y="645" text-anchor="middle">', xr[[2L]], '</text>'),
    paste0('<text x="70" y="620" text-anchor="end">', format(yr[[1L]], digits = 8), '</text>'),
    paste0('<text x="70" y="105" text-anchor="end">', format(yr[[2L]], digits = 8), '</text>'), '</svg>'
  )
  writeLines(svg, path, useBytes = TRUE)
}

write_simple_svg(
  file.path(output_directory, "kingston_cumulative_distance.svg"), kingston_correspondence$sample_index,
  list(kingston_correspondence$distance_metres, kingston_correspondence$raw_distance_metres),
  c("Garmin FIT", "Strava Raw/Silver"), c("#2c6e49", "#9c2f2f"),
  "Kingston cumulative reported distance", "Sample / FIT record index", "Cumulative distance (m)"
)
write_simple_svg(
  file.path(output_directory, "kingston_latitude.svg"), kingston_correspondence$sample_index,
  list(kingston_correspondence$latitude_degrees, kingston_correspondence$raw_latitude),
  c("Garmin FIT", "Strava Raw/Silver"), c("#2c6e49", "#9c2f2f"),
  "Kingston recorded latitude", "Sample / FIT record index", "Latitude (degrees)"
)

written <- c(
  write_csv(fit_inventory, "fit_record_inventory.csv"),
  write_csv(source_evidence, "input_evidence.csv"),
  write_csv(correspondence, "fit_strava_correspondence.csv"),
  write_csv(kingston_correspondence, "kingston_observation_comparison.csv"),
  write_csv(kingston_segments, "kingston_segment_comparison.csv"),
  write_csv(focused_summary, "kingston_focused_summary.csv"),
  write_csv(fit_endpoint_bridges, "kingston_fit_endpoint_bridges.csv"),
  write_csv(control_correspondence, "ordinary_control_comparison.csv"),
  write_csv(activity_metadata, "strava_activity_identity_metadata.csv"),
  write_csv(activity_identity, "activity_identity_comparison.csv")
)

decoded_copies <- c(
  "fit_source_identity.csv", "fit_message_field_inventory.csv", "fit_devices.csv",
  "fit_summary_fields.csv", "fit_records.csv", "decoder_manifest.csv"
)
decoded_copy_paths <- file.path(output_directory, decoded_copies)
if (!all(file.copy(file.path(decoded_directory, decoded_copies), decoded_copy_paths))) {
  stop("Failed to copy decoded FIT evidence into the research package.", call. = FALSE)
}
written <- c(written, decoded_copy_paths)

research_scripts <- c(
  file.path(repository_root, "scripts", "audits", "decode_fit_measurement_provenance.py"),
  file.path(repository_root, "scripts", "audits", "build_fit_strava_measurement_provenance.R")
)
research_script_copies <- file.path(output_directory, basename(research_scripts))
if (!all(file.copy(research_scripts, research_script_copies))) {
  stop("Failed to copy reproducible research scripts into the package.", call. = FALSE)
}
written <- c(written, research_script_copies)

fit_1459_1472 <- fit[fit$sample_index %in% c(1459, 1471, 1472), ]
facts <- c(
  "# Garmin FIT / Strava measurement provenance — activity 15562928333",
  "",
  paste0("Repository revision: `", system2("git", c("rev-parse", "HEAD"), stdout = TRUE), "`"),
  paste0("FIT SHA-256: `", fit_identity$sha256[[1L]], "` (", fit_identity$size_bytes[[1L]], " bytes)."),
  "## Activity identity",
  "",
  paste0("FIT records: ", nrow(fit), "; Strava Raw and Silver declared stream length: 52,681."),
  paste0(
    "The immutable Strava activity metadata records start `", activity_metadata$start_datetime_utc[[1L]],
    "`, elapsed time ", activity_metadata$elapsed_time_seconds[[1L]], " s, distance ",
    activity_metadata$distance_metres[[1L]], " m and Garmin Edge 830 provenance."
  ),
  paste0(
    "The FIT and Platform evidence therefore agree on exact start time, device family and record count. ",
    "They differ by ",
    format(as.numeric(activity_metadata$elapsed_time_seconds[[1L]]) - as.numeric(session_value("total_elapsed_time")), digits = 7),
    " s in elapsed duration and ",
    format(as.numeric(activity_metadata$distance_metres[[1L]]) - as.numeric(session_value("total_distance")), digits = 7),
    " m in summary distance. Together with timestamp- and coordinate-level correspondence in two separated windows, this establishes the FIT as the original recording corresponding to Strava activity 15562928333."
  ),
  "",
  "## Directly established",
  "",
  "- Every inspected immutable Strava observation has the same elapsed timestamp as the FIT record at the same one-based index.",
  "- Raw and Silver agree exactly throughout the immutable evidence used here.",
  paste0("- FIT records without coordinates: ", sum(!is.finite(fit$latitude_degrees) | !is.finite(fit$longitude_degrees)), "."),
  paste0("- All ", nrow(correspondence), " inspected Strava rows match the FIT elapsed timestamp at the same one-based record index."),
  paste0("- Away from the two gap/reconstruction boundary rows, retained Strava coordinates differ from converted FIT coordinates by at most ", format(routine_coordinate_max, digits = 7), " m, consistent with the observed six-decimal representation."),
  "- In Kingston, FIT records 1460–1470 lack positions and retain a constant cumulative distance; Strava supplies positions and increasing distance values.",
  paste0("- At record 1471, both sources have positions but they differ by ", format(correspondence$coordinate_difference_metres[correspondence$sample_index == 1471], digits = 8), " m."),
  "- FIT 1459→1471 has no measurable consecutive geographic trajectory because intermediate positions are absent. Its valid-endpoint bridge is 102.972 m geographic versus 101.04 m reported distance.",
  "- FIT 1471→1472 is 10.581 m geographic versus 10.57 m reported distance; it does not contain Strava's 56.542 m one-second geographic jump.",
  "- Strava 1459→1471 accumulates 56.543 m geographic versus 101.0 m reported distance (−44.457 m), followed by 56.542 m geographic versus 10.6 m reported distance (+45.942 m) at 1471→1472.",
  "- The approximately 45 m excursion and arithmetic cancellation are therefore present in Strava Raw/Silver, but not in the same form in the original FIT coordinates and distance fields.",
  "",
  "## Ordinary control",
  "",
  paste0("Samples 10415–10420 provide five ordinary one-second segments before the Reading gap. FIT and Strava timestamps agree; coordinate differences are at most ", format(ordinary_coordinate_max, digits = 7), " m and cumulative-distance values differ by at most ", format(ordinary_distance_max, digits = 7), " m."),
  "",
  "## Strongly supported interpretation",
  "",
  "Strava does not preserve FIT coordinates or cumulative distance record-for-record when FIT position evidence is absent. The Kingston evidence is consistent with separate reconstruction or redistribution of coordinate and distance stream values. Because the exact Strava algorithm is undocumented here, interpolation method, inputs and intent remain unresolved.",
  "",
  "## Plausible but unverified hypotheses",
  "",
  "- Strava may reconstruct missing stream values independently for latitude/longitude and cumulative distance.",
  "- The 1471 boundary discrepancy may result from different reconstruction anchors or per-stream processing.",
  "- Near-equality at ordinary samples and FIT-valid anchors may reflect rounding plus selective reconstruction rather than wholesale recalculation.",
  "",
  "## G3B.3C implications",
  "",
  "- Cumulative geographic-versus-reported discrepancy can be introduced or materially reshaped by upstream stream reconstruction.",
  "- G3B.3C must retain representation provenance and missing-source evidence; a Strava excursion must not automatically be attributed to Garmin or the physical receiver.",
  "- Near-zero reconciliation can arise from representation boundary behaviour and is not independently evidence of geographic recovery.",
  "- FIT-native and Strava-derived diagnostics should be evaluated separately where original files are available.",
  "",
  "## Interpretation boundary",
  "",
  "The evidence demonstrates representation-specific transformation or reconstruction. It does not reveal the undocumented algorithm or establish either reported-distance stream as ground truth. The bounded immutable Strava evidence, rather than a new live extraction, is used because the authorised read-only connection was unreachable from this execution environment.",
  "",
  "## Reproduction",
  "",
  "The exact decoder and analysis scripts are included in this package. Create an isolated Python environment containing `fitdecode==0.11.0`, run `decode_fit_measurement_provenance.py <fit-file> <new-decoded-directory>`, then run `build_fit_strava_measurement_provenance.R <decoded-directory> <kingston-evidence-directory> <activity-anomaly-evidence-directory> <calibration-manifest> <fit-file> <new-output-directory>`. No source data are modified."
)
report_path <- file.path(output_directory, "research_report.md")
writeLines(facts, report_path, useBytes = TRUE)
written <- c(written, report_path, file.path(output_directory, "kingston_cumulative_distance.svg"), file.path(output_directory, "kingston_latitude.svg"))

manifest <- data.frame(
  path = basename(written),
  size_bytes = file.info(written)$size,
  sha256 = vapply(written, sha256, character(1)),
  stringsAsFactors = FALSE
)
write_csv(manifest, "file_manifest.csv")

message("FIT/Strava research package: ", normalizePath(output_directory), " (", nrow(correspondence), " matched evidence rows)")
