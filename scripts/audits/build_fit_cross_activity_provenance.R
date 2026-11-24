#!/usr/bin/env Rscript

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 3L) {
  stop(
    "Usage: build_fit_cross_activity_provenance.R <decoded-root> <stage2c-root> <output-directory>",
    call. = FALSE
  )
}

repo <- normalizePath(getwd(), winslash = "/", mustWork = TRUE)
source(file.path(repo, "R", "quality", "gps_measurement_foundation.R"))

decoded_root <- normalizePath(path.expand(args[[1L]]), winslash = "/", mustWork = TRUE)
stage2c_root <- normalizePath(path.expand(args[[2L]]), winslash = "/", mustWork = TRUE)
output <- path.expand(args[[3L]])
if (file.exists(output)) stop("Refusing existing output destination: ", output, call. = FALSE)
dir.create(output, recursive = TRUE, showWarnings = FALSE)

read_csv <- function(path, ...) utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE, ...)
write_csv <- function(x, name) {
  path <- file.path(output, name)
  utils::write.csv(x, path, row.names = FALSE, na = "")
  path
}
sha256 <- function(path) digest::digest(path, algo = "sha256", file = TRUE)

verify_manifest <- function(directory, name = "file_manifest.csv") {
  path <- file.path(directory, name)
  manifest <- read_csv(path)
  files <- file.path(directory, manifest$path)
  if (any(!file.exists(files))) stop("Manifest content missing: ", path, call. = FALSE)
  actual <- vapply(files, sha256, character(1))
  if (any(unname(actual) != manifest$sha256)) stop("Manifest hash mismatch: ", path, call. = FALSE)
  data.frame(
    manifest_path = normalizePath(path), manifest_sha256 = sha256(path),
    entry_count = nrow(manifest), verification = "PASS", stringsAsFactors = FALSE
  )
}

cases <- data.frame(
  activity_id = c("31690375", "1128729284", "44605096"),
  case_key = c("cannon_street", "underground_car_park", "ordinary_control"),
  start_utc = c("2011-12-20 17:07:00", "2017-08-10 07:02:29", "2013-03-14 07:38:28"),
  platform_sample_count = c(1304L, 1542L, 2083L),
  from_sample = c(1L, 333L, 755L), to_sample = c(139L, 394L, 816L),
  evidence_directory = c(
    "STAGE2C_EPISODE_31690375_INITIAL_ACQUISITION",
    "STAGE2C_STANDARD_MEASUREMENT_CONTRADICTION_1128729284_363",
    "STAGE2C_STANDARD_ORDINARY_MOVEMENT_44605096_785"
  ),
  fit_path = c(
    "/Users/tim/Documents/Cycling/Rides Archive/2011/2011-12-20-17-07-00.fit",
    "/Users/tim/Documents/Cycling/Rides Archive/2017/2017-08-10-08-02-29.fit",
    "/Users/tim/Documents/Cycling/Rides Archive/2013/2013-03-14-07-38-28.fit"
  ),
  stringsAsFactors = FALSE
)

recon_dir <- "/Users/tim/Documents/Cycling/audits/gps-fit-archive-reconnaissance-v1-2026-11-23"
kingston_dir <- "/Users/tim/Documents/Cycling/audits/garmin-fit-strava-provenance-v1-15562928333-2026-11-23"
manifest_verification <- rbind(verify_manifest(recon_dir), verify_manifest(kingston_dir))
write_csv(manifest_verification, "source_manifest_verification.csv")

recon <- read_csv(file.path(recon_dir, "fit_metadata_reconnaissance.csv"))
selection <- read_csv(file.path(recon_dir, "candidate_selection.csv"), colClasses = c(activity_id = "character"))
input_sources <- list()
field_inventories <- list()
case_summaries <- list()
cross_case <- list()

parse_utc <- function(x) as.POSIXct(sub("\\+00:00$", "", x), format = "%Y-%m-%dT%H:%M:%S", tz = "UTC")

measure_rows <- function(rows, latitude, longitude, distance, representation) {
  measured <- measure_gps_track(data.frame(
    activity_id = as.character(rows$activity_id), sample_index = rows$sample_index,
    latitude = rows[[latitude]], longitude = rows[[longitude]],
    time_seconds = rows$time_seconds, distance_metres = rows[[distance]],
    stringsAsFactors = FALSE
  ))$segments
  measured$representation <- representation
  measured
}

safe_sum <- function(x) if (length(x) == 0L || any(!is.finite(x))) NA_real_ else sum(x)

for (i in seq_len(nrow(cases))) {
  case <- cases[i, ]
  id <- case$activity_id
  key <- case$case_key
  decoded <- file.path(decoded_root, id)
  evidence <- file.path(stage2c_root, case$evidence_directory)
  fit <- read_csv(file.path(decoded, "fit_records.csv"), colClasses = c(timestamp_utc = "character"))
  fit_identity <- read_csv(file.path(decoded, "fit_source_identity.csv"))
  if (sha256(case$fit_path) != fit_identity$sha256[[1L]]) stop("FIT hash changed: ", id, call. = FALSE)
  recon_row <- recon[normalizePath(recon$fit_path) == normalizePath(case$fit_path), ]
  selection_row <- selection[selection$activity_id == id, ]
  if (nrow(recon_row) != 1L || recon_row$sha256[[1L]] != fit_identity$sha256[[1L]] || nrow(selection_row) != 1L) {
    stop("FIT identity disagrees with reconnaissance: ", id, call. = FALSE)
  }

  strava <- read_csv(
    file.path(evidence, "raw_silver_positional_comparison.csv"),
    colClasses = c(activity_id = "character")
  )
  if (!identical(range(strava$sample_index), c(case$from_sample, case$to_sample))) {
    stop("Unexpected Stage 2C sample bounds: ", id, call. = FALSE)
  }
  if (any(strava$any_mismatch)) stop("Raw/Silver mismatch in immutable evidence: ", id, call. = FALSE)

  fit$fit_timestamp <- parse_utc(fit$timestamp_utc)
  fit$timestamp_key <- format(fit$fit_timestamp, "%Y-%m-%dT%H:%M:%S", tz = "UTC")
  strava$time_seconds <- strava$raw_time_seconds
  strava$absolute_timestamp <- as.POSIXct(case$start_utc, tz = "UTC") + strava$raw_time_seconds
  strava$timestamp_key <- format(strava$absolute_timestamp, "%Y-%m-%dT%H:%M:%S", tz = "UTC")

  fit_timestamp_counts <- table(fit$timestamp_key)
  strava_timestamp_counts <- table(strava$timestamp_key)
  strava$fit_timestamp_candidate_count <- as.integer(fit_timestamp_counts[strava$timestamp_key])
  strava$fit_timestamp_candidate_count[is.na(strava$fit_timestamp_candidate_count)] <- 0L
  fit_unique <- fit[!duplicated(fit$timestamp_key) & !duplicated(fit$timestamp_key, fromLast = TRUE), ]
  correspondence <- merge(
    strava, fit_unique[, c(
      "fit_record_index", "timestamp_key", "timestamp_utc", "elapsed_from_first_record_seconds",
      "latitude_degrees", "longitude_degrees", "distance_metres",
      "speed_metres_per_second", "enhanced_speed_metres_per_second"
    )],
    by = "timestamp_key", all.x = TRUE, sort = FALSE
  )
  correspondence <- correspondence[match(strava$sample_index, correspondence$sample_index), ]
  names(correspondence)[names(correspondence) == "latitude_degrees"] <- "fit_latitude"
  names(correspondence)[names(correspondence) == "longitude_degrees"] <- "fit_longitude"
  names(correspondence)[names(correspondence) == "distance_metres"] <- "fit_reported_distance_metres"
  correspondence$fit_position_available <- is.finite(correspondence$fit_latitude) & is.finite(correspondence$fit_longitude)
  correspondence$strava_position_available <- is.finite(correspondence$raw_latitude) & is.finite(correspondence$raw_longitude)
  correspondence$coordinate_difference_metres <- NA_real_
  both <- correspondence$fit_position_available & correspondence$strava_position_available
  correspondence$coordinate_difference_metres[both] <- gps_measure_haversine_metres(
    correspondence$fit_latitude[both], correspondence$fit_longitude[both],
    correspondence$raw_latitude[both], correspondence$raw_longitude[both]
  )
  correspondence$reported_distance_difference_metres <-
    correspondence$raw_distance_metres - correspondence$fit_reported_distance_metres
  correspondence$correspondence_status <- ifelse(
    correspondence$fit_timestamp_candidate_count == 0L, "NO_FIT_TIMESTAMP_MATCH",
    ifelse(correspondence$fit_timestamp_candidate_count > 1L, "AMBIGUOUS_FIT_TIMESTAMP",
      ifelse(!correspondence$fit_position_available & correspondence$strava_position_available,
        "FIT_POSITION_MISSING_STRAVA_PRESENT", "UNIQUE_TIMESTAMP_MATCH")))

  compact_correspondence <- correspondence[, c(
    "activity_id", "sample_index", "timestamp_key", "raw_time_seconds", "raw_latitude",
    "raw_longitude", "raw_distance_metres", "silver_time_seconds", "silver_latitude",
    "silver_longitude", "silver_distance_metres", "fit_record_index", "timestamp_utc",
    "elapsed_from_first_record_seconds", "fit_latitude", "fit_longitude",
    "fit_reported_distance_metres", "fit_timestamp_candidate_count", "correspondence_status",
    "coordinate_difference_metres", "reported_distance_difference_metres"
  )]
  write_csv(compact_correspondence, paste0(key, "_record_correspondence.csv"))

  strava_segments <- measure_rows(strava, "raw_latitude", "raw_longitude", "raw_distance_metres", "STRAVA_RAW_AND_SILVER")
  fit_window_rows <- data.frame(
    activity_id = id, sample_index = correspondence$sample_index,
    latitude = correspondence$fit_latitude, longitude = correspondence$fit_longitude,
    time_seconds = correspondence$raw_time_seconds,
    distance = correspondence$fit_reported_distance_metres, stringsAsFactors = FALSE
  )
  fit_window_segments <- measure_rows(
    fit_window_rows, "latitude", "longitude", "distance", "GARMIN_FIT_TIMESTAMP_MATCHED"
  )
  comparison_columns <- intersect(names(strava_segments), names(fit_window_segments))
  segment_comparison <- rbind(strava_segments[, comparison_columns], fit_window_segments[, comparison_columns])
  segment_comparison <- segment_comparison[order(segment_comparison$from_sample_index, segment_comparison$representation), ]
  write_csv(segment_comparison, paste0(key, "_segment_measurements.csv"))

  fit_in_window <- fit[fit$fit_timestamp >= min(strava$absolute_timestamp) &
    fit$fit_timestamp <= max(strava$absolute_timestamp), ]
  fit_in_window$strava_timestamp_match_count <- as.integer(strava_timestamp_counts[fit_in_window$timestamp_key])
  fit_in_window$strava_timestamp_match_count[is.na(fit_in_window$strava_timestamp_match_count)] <- 0L
  unmatched_fit <- fit_in_window[fit_in_window$strava_timestamp_match_count == 0L, c(
    "fit_record_index", "timestamp_utc", "elapsed_from_first_record_seconds",
    "latitude_degrees", "longitude_degrees", "distance_metres", "strava_timestamp_match_count"
  )]
  write_csv(unmatched_fit, paste0(key, "_unmatched_fit_records_in_window.csv"))

  full_fit_timestamp_duplicate_count <- sum(duplicated(fit$timestamp_key))
  fit_position_missing_count <- sum(!is.finite(fit$latitude_degrees) | !is.finite(fit$longitude_degrees))
  window_status <- table(factor(correspondence$correspondence_status, levels = c(
    "UNIQUE_TIMESTAMP_MATCH", "FIT_POSITION_MISSING_STRAVA_PRESENT",
    "NO_FIT_TIMESTAMP_MATCH", "AMBIGUOUS_FIT_TIMESTAMP")))
  summary <- data.frame(
    activity_id = id, case_key = key,
    fit_record_count = nrow(fit), platform_sample_count = case$platform_sample_count,
    record_count_difference = nrow(fit) - case$platform_sample_count,
    fit_records_without_position = fit_position_missing_count,
    fit_duplicate_timestamp_count = full_fit_timestamp_duplicate_count,
    window_strava_observations = nrow(strava),
    window_unique_timestamp_matches = unname(window_status[["UNIQUE_TIMESTAMP_MATCH"]]),
    window_fit_missing_strava_present = unname(window_status[["FIT_POSITION_MISSING_STRAVA_PRESENT"]]),
    window_no_fit_timestamp_match = unname(window_status[["NO_FIT_TIMESTAMP_MATCH"]]),
    window_ambiguous_fit_timestamp = unname(window_status[["AMBIGUOUS_FIT_TIMESTAMP"]]),
    window_max_coordinate_difference_metres = if (any(both)) max(correspondence$coordinate_difference_metres[both]) else NA_real_,
    window_max_absolute_reported_distance_difference_metres = max(abs(correspondence$reported_distance_difference_metres), na.rm = TRUE),
    raw_silver_mismatch_count = sum(strava$any_mismatch),
    stringsAsFactors = FALSE
  )
  case_summaries[[key]] <- summary

  field_inventory <- read_csv(file.path(decoded, "fit_message_field_inventory.csv"))
  field_inventory$activity_id <- id
  field_inventories[[key]] <- field_inventory
  input_sources[[key]] <- data.frame(
    activity_id = id,
    source_type = c("GARMIN_FIT", "STAGE2C_RAW_SILVER_EVIDENCE", "DECODER_MANIFEST"),
    path = c(case$fit_path, file.path(evidence, "raw_silver_positional_comparison.csv"), file.path(decoded, "decoder_manifest.csv")),
    sha256 = vapply(c(case$fit_path, file.path(evidence, "raw_silver_positional_comparison.csv"), file.path(decoded, "decoder_manifest.csv")), sha256, character(1)),
    stringsAsFactors = FALSE
  )

  grDevices::pdf(file.path(output, paste0(key, "_coordinate_comparison.pdf")), width = 9, height = 5)
  plot(strava$sample_index, strava$raw_latitude, type = "l", col = "#0072B2", lwd = 2,
       xlab = "Strava sample index", ylab = "Latitude (degrees)", main = paste(id, "coordinate comparison"))
  points(correspondence$sample_index[both], correspondence$fit_latitude[both], col = "#D55E00", pch = 16, cex = 0.55)
  legend("topright", c("Strava Raw/Silver", "timestamp-matched FIT"), col = c("#0072B2", "#D55E00"), lty = c(1, NA), pch = c(NA, 16), bty = "n")
  dev.off()

  grDevices::pdf(file.path(output, paste0(key, "_reported_distance_comparison.pdf")), width = 9, height = 5)
  plot(strava$sample_index, strava$raw_distance_metres, type = "l", col = "#0072B2", lwd = 2,
       xlab = "Strava sample index", ylab = "Cumulative reported distance (m)", main = paste(id, "reported distance comparison"))
  points(correspondence$sample_index, correspondence$fit_reported_distance_metres, col = "#D55E00", pch = 16, cex = 0.55)
  legend("topright", c("Strava Raw/Silver", "timestamp-matched FIT"), col = c("#0072B2", "#D55E00"), lty = c(1, NA), pch = c(NA, 16), bty = "n")
  dev.off()
}

case_summary <- do.call(rbind, case_summaries)
write_csv(case_summary, "case_correspondence_summary.csv")
write_csv(do.call(rbind, input_sources), "input_sources.csv")
write_csv(do.call(rbind, field_inventories), "fit_message_field_inventory.csv")

# Focused, independently inspectable scientific comparisons.
read_segments <- function(key) read_csv(file.path(output, paste0(key, "_segment_measurements.csv")))
summarise_interval <- function(key, representation, from, to, label) {
  rows <- read_segments(key)
  rows <- rows[rows$representation == representation & rows$from_sample_index >= from & rows$to_sample_index <= to, ]
  data.frame(
    case_key = key, interval = label, representation = representation,
    from_reference = from, to_reference = to, segment_count = nrow(rows),
    geographic_distance_metres = safe_sum(rows$geographic_displacement_metres),
    reported_distance_change_metres = safe_sum(rows$device_distance_difference_metres),
    signed_discrepancy_metres = safe_sum(rows$gps_device_distance_signed_difference_metres),
    stringsAsFactors = FALSE
  )
}

focused <- rbind(
  summarise_interval("cannon_street", "STRAVA_RAW_AND_SILVER", 86, 109, "displacement_onset_to_recovery"),
  summarise_interval("cannon_street", "GARMIN_FIT_TIMESTAMP_MATCHED", 86, 109, "displacement_onset_to_recovery"),
  summarise_interval("underground_car_park", "STRAVA_RAW_AND_SILVER", 358, 370, "disturbance_and_recovery"),
  summarise_interval("underground_car_park", "GARMIN_FIT_TIMESTAMP_MATCHED", 358, 370, "disturbance_and_recovery"),
  summarise_interval("ordinary_control", "STRAVA_RAW_AND_SILVER", 785, 786, "accepted_focus_segment"),
  summarise_interval("ordinary_control", "GARMIN_FIT_TIMESTAMP_MATCHED", 785, 786, "accepted_focus_segment")
)
write_csv(focused, "focused_measurement_summary.csv")

decoder_copy <- file.path(output, "decode_fit_measurement_provenance.py")
builder_copy <- file.path(output, "build_fit_cross_activity_provenance.R")
file.copy(file.path(repo, "scripts", "audits", "decode_fit_measurement_provenance.py"), decoder_copy)
file.copy(file.path(repo, "scripts", "audits", "build_fit_cross_activity_provenance.R"), builder_copy)
file.copy(file.path(repo, "scripts", "audits", "requirements-fit-provenance.txt"), file.path(output, "requirements-fit-provenance.txt"))

manifest_files <- sort(list.files(output, full.names = TRUE))
manifest_files <- manifest_files[basename(manifest_files) != "file_manifest.csv"]
manifest <- data.frame(
  path = basename(manifest_files), size_bytes = file.info(manifest_files)$size,
  sha256 = vapply(manifest_files, sha256, character(1)), stringsAsFactors = FALSE
)
write_csv(manifest, "file_manifest.csv")
