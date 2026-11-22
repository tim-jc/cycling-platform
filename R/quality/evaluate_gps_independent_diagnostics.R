GPS_G3B3B_RESEARCH_VERSION <- "gps-independent-diagnostics-g3b3b-v1"

gps_g3b3b_reference_parameters <- function() {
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
      minimum_displacement_metres = 2, turn_reference_degrees = 60,
      return_direction_tolerance_degrees = 20
    ),
    distance = list(
      absolute_reference_metres = 10, relative_reference = 0.5,
      stagnation_displacement_reference_metres = 5
    )
  )
}

gps_g3b3b_evidence_directories <- function(roots) {
  paths <- unlist(lapply(roots, list.dirs, recursive = FALSE, full.names = TRUE))
  sort(paths[
    file.exists(file.path(paths, "reference_window_observations.csv")) &
      file.exists(file.path(paths, "descriptive_segments.csv"))
  ])
}

gps_g3b3b_read_case <- function(path) {
  observations <- utils::read.csv(
    file.path(path, "reference_window_observations.csv"),
    colClasses = c(activity_id = "character"), check.names = FALSE
  )
  measured <- measure_gps_track(observations)
  list(request_id = basename(path), observations = observations, measured = measured)
}

gps_g3b3b_evaluate_case <- function(case, parameters = gps_g3b3b_reference_parameters()) {
  findings <- gps_independent_diagnostics(case$measured, parameters)
  findings$request_id <- case$request_id
  findings$research_version <- GPS_G3B3B_RESEARCH_VERSION
  findings[, c("research_version", "request_id", setdiff(names(findings), c("research_version", "request_id"))), drop = FALSE]
}

gps_g3b3b_case_matrix <- function(findings) {
  counts <- stats::aggregate(
    rep(1L, nrow(findings)),
    findings[c("request_id", "activity_id", "diagnostic_family", "evidence_state")],
    sum
  )
  names(counts)[[5L]] <- "finding_count"
  counts[order(counts$request_id, counts$diagnostic_family, counts$evidence_state), , drop = FALSE]
}

gps_g3b3b_parameter_variants <- function() {
  reference <- gps_g3b3b_reference_parameters()
  variants <- list()
  add <- function(family, name, values) {
    candidate <- reference
    candidate[[family]][names(values)] <- values
    variants[[paste(family, name, sep = "__")]] <<- candidate
  }
  for (value in c(30, 60, 300)) add("spatiotemporal", paste0("gap_", value), c(gap_seconds = value))
  for (value in c(15, 25, 40)) add("speed", paste0("speed_", value), c(speed_reference_metres_per_second = value))
  for (value in c(5, 20, 40)) add("speed", paste0("change_", value), c(speed_change_reference_metres_per_second = value))
  for (value in c(2, 3, 5)) add("repetition", paste0("run_", value), c(minimum_run_observations = value))
  for (value in c(0.5, 2, 5)) add("direction", paste0("scale_", value), c(minimum_displacement_metres = value))
  for (value in c(30, 60, 120)) add("direction", paste0("turn_", value), c(turn_reference_degrees = value))
  for (value in c(2, 10, 25)) add("distance", paste0("absolute_", value), c(absolute_reference_metres = value))
  for (value in c(0.1, 0.25, 0.5)) add("distance", paste0("relative_", value), c(relative_reference = value))
  variants
}

gps_g3b3b_sensitivity <- function(cases) {
  variants <- gps_g3b3b_parameter_variants()
  rows <- list(); counter <- 0L
  for (variant_name in names(variants)) {
    findings <- gps_diagnostic_bind(lapply(cases, gps_g3b3b_evaluate_case, parameters = variants[[variant_name]]))
    family <- sub("__.*", "", variant_name)
    family_code <- c(
      spatiotemporal = "A_SPATIOTEMPORAL", repetition = "B_REPETITION",
      speed = "C_SPEED", direction = "D_DIRECTION", distance = "E_DISTANCE_CONSISTENCY"
    )[[family]]
    findings <- findings[findings$diagnostic_family == family_code, , drop = FALSE]
    counts <- as.data.frame(table(findings$evidence_state), stringsAsFactors = FALSE)
    for (index in seq_len(nrow(counts))) {
      counter <- counter + 1L
      rows[[counter]] <- data.frame(
        variant = variant_name, diagnostic_family = family_code,
        evidence_state = as.character(counts$Var1[[index]]),
        finding_count = as.integer(counts$Freq[[index]]),
        parameter_values = unique(findings$parameter_values)[[1L]],
        interpretation = "Exploratory count only; not prevalence, sensitivity, specificity or threshold selection.",
        stringsAsFactors = FALSE
      )
    }
  }
  do.call(rbind, rows)
}

gps_g3b3b_counterexamples <- function() {
  data.frame(
    diagnostic_family = c(
      "A_SPATIOTEMPORAL", "A_SPATIOTEMPORAL", "B_REPETITION", "B_REPETITION",
      "C_SPEED", "C_SPEED", "D_DIRECTION", "D_DIRECTION",
      "E_DISTANCE_CONSISTENCY", "E_DISTANCE_CONSISTENCY"
    ),
    example_type = c(
      "SYNTHETIC", "CALIBRATION", "SYNTHETIC", "CALIBRATION", "SYNTHETIC",
      "CALIBRATION", "SYNTHETIC", "CALIBRATION", "CALIBRATION", "CALIBRATION"
    ),
    example = c(
      "Coffee stop with negligible displacement versus suspended recording with later movement",
      "48062184 5857-5858 and 31856627 6239-6240: credible endpoints do not establish connecting geometry",
      "Stationary advancing time versus duplicate timestamps versus frozen coordinates with reported movement",
      "31722499 samples 1-20: geographically correct repeated coordinates and times",
      "Legitimate high-speed movement versus short positional excursion",
      "31690375 samples 87-108: displaced positions with locally plausible movement",
      "Hairpin or junction versus paired positional excursion and return",
      "Kingston sustained uniform direction and office onset with an ordinary bearing change",
      "Credible movement with isolated disagreement",
      "Kingston disagreement versus office disturbance with close agreement"
    ),
    limitation_demonstrated = c(
      "Elapsed time alone cannot identify mode, missing route or endpoint error.",
      "Endpoint credibility and connecting geometry are separate.",
      "Repetition mechanism is unobserved.",
      "Repetition is not inherently adverse.",
      "Plausibility references require contextual interpretation.",
      "Ordinary speed does not establish absolute accuracy.",
      "Directional pattern is not unique to error.",
      "Uniformity and ordinary changes can coexist with displacement.",
      "Disagreement is not necessarily positional error.",
      "Agreement is not necessarily positional accuracy."
    ),
    stringsAsFactors = FALSE
  )
}

gps_g3b3b_write_svg_scatter <- function(
  path, x, y, title, x_label, y_label, log_x = FALSE, log_y = FALSE,
  connect = FALSE, colour = "#3568a8"
) {
  valid <- is.finite(x) & is.finite(y)
  x <- x[valid]; y <- y[valid]
  x_display <- x; y_display <- y
  if (log_x) x <- log10(pmax(x, 0.01))
  if (log_y) y <- log10(pmax(y, 0.01))
  scale_axis <- function(values, low, high) {
    if (!length(values)) return(numeric())
    range <- range(values)
    if (diff(range) == 0) return(rep((low + high) / 2, length(values)))
    low + (values - range[[1L]]) / diff(range) * (high - low)
  }
  sx <- scale_axis(x, 80, 920)
  sy <- 620 - scale_axis(y, 0, 540)
  escape <- function(value) {
    value <- gsub("&", "&amp;", value, fixed = TRUE)
    value <- gsub("<", "&lt;", value, fixed = TRUE)
    gsub(">", "&gt;", value, fixed = TRUE)
  }
  marks <- if (!length(sx)) {
    '<text x="500" y="350" text-anchor="middle">No finite evidence</text>'
  } else {
    points <- paste0('<circle cx="', format(sx, digits = 10), '" cy="',
      format(sy, digits = 10), '" r="3" fill="', colour, '"/>')
    if (connect) {
      line <- paste0('<polyline points="', paste(paste(sx, sy, sep = ","), collapse = " "),
        '" fill="none" stroke="', colour, '" stroke-width="1"/>')
      c(line, points)
    } else points
  }
  svg <- c(
    '<svg xmlns="http://www.w3.org/2000/svg" width="1000" height="700" viewBox="0 0 1000 700">',
    '<rect width="1000" height="700" fill="white"/>',
    paste0('<text x="500" y="35" text-anchor="middle" font-size="22">', escape(title), '</text>'),
    '<line x1="80" y1="620" x2="920" y2="620" stroke="black"/>',
    '<line x1="80" y1="80" x2="80" y2="620" stroke="black"/>',
    if (length(x_display)) paste0('<text x="80" y="640" text-anchor="middle" font-size="11">',
      escape(gps_diagnostic_number(min(x_display), 7L)), '</text>') else "",
    if (length(x_display)) paste0('<text x="920" y="640" text-anchor="middle" font-size="11">',
      escape(gps_diagnostic_number(max(x_display), 7L)), '</text>') else "",
    if (length(y_display)) paste0('<text x="72" y="620" text-anchor="end" font-size="11">',
      escape(gps_diagnostic_number(min(y_display), 7L)), '</text>') else "",
    if (length(y_display)) paste0('<text x="72" y="85" text-anchor="end" font-size="11">',
      escape(gps_diagnostic_number(max(y_display), 7L)), '</text>') else "",
    paste0('<text x="500" y="675" text-anchor="middle">', escape(x_label), '</text>'),
    paste0('<text x="20" y="350" text-anchor="middle" transform="rotate(-90 20 350)">', escape(y_label), '</text>'),
    marks, '</svg>'
  )
  writeLines(svg, path, useBytes = TRUE)
  invisible(path)
}

gps_g3b3b_visuals <- function(cases, output_paths) {
  all_segments <- do.call(rbind, lapply(cases, function(case) {
    result <- case$measured$segments
    result$request_id <- case$request_id
    result
  }))
  gps_g3b3b_write_svg_scatter(
    output_paths[[1L]], all_segments$elapsed_time_difference_seconds,
    all_segments$geographic_displacement_metres,
    "Calibration spatiotemporal evidence", "Elapsed time (seconds, log)",
    "Geographic distance (metres, log)", log_x = TRUE, log_y = TRUE
  )
  repetition <- cases[[which(vapply(cases, function(x) grepl("START_DUPLICATES", x$request_id), logical(1)))[[1L]]]]
  observations <- repetition$measured$observations
  gps_g3b3b_write_svg_scatter(
    output_paths[[2L]], observations$sample_index, observations$time_seconds,
    "Legitimate initial repetition", "Original sample index",
    "Recorded elapsed time (seconds)", connect = TRUE
  )
  kingston <- cases[[which(vapply(cases, function(x) grepl("KINGSTON", x$request_id), logical(1)))[[1L]]]]
  segments <- kingston$measured$segments
  gps_g3b3b_write_svg_scatter(
    output_paths[[3L]], segments$to_sample_index,
    segments$gps_device_distance_signed_difference_metres,
    "Kingston local distance consistency", "To sample",
    "Geographic minus reported distance (metres)", connect = TRUE
  )
  gps_g3b3b_write_svg_scatter(
    output_paths[[4L]], all_segments$geographic_displacement_metres,
    all_segments$bearing_change_degrees,
    "Bearing change depends on movement scale", "Geographic displacement (metres, log)",
    "Bearing change (degrees)", log_x = TRUE, colour = "#8a4b9d"
  )
}

write_gps_g3b3b_research_package <- function(
  stage2c_root, supplementary_root, accepted_package_root, output_directory,
  repository_root = getwd(), repository_revision
) {
  if (length(repository_revision) != 1L || is.na(repository_revision) ||
      !grepl("^[0-9a-f]{40}$", repository_revision)) {
    stop("A full immutable repository revision is required.", call. = FALSE)
  }
  verify_stage2ca_file_manifest(file.path(stage2c_root, "file_manifest.csv"))
  verify_stage2ca_file_manifest(file.path(supplementary_root, "file_manifest.csv"))
  verify_stage2ca_file_manifest(file.path(accepted_package_root, "file_manifest.csv"))
  filenames <- c(
    "diagnostic_findings.csv", "calibration_case_matrix.csv",
    "parameter_sensitivity.csv", "counterexample_register.csv",
    "spatiotemporal_evidence.svg", "repetition_sequence.svg",
    "kingston_local_diagnostics.svg", "direction_scale.svg",
    "research_summary.md", "input_manifest.csv", "file_manifest.csv"
  )
  destination <- validate_track_evidence_output_destination(
    output_directory, filenames, repository_root
  )
  dir.create(destination$output_directory, recursive = TRUE, showWarnings = FALSE)
  cases <- lapply(
    gps_g3b3b_evidence_directories(c(stage2c_root, supplementary_root)),
    gps_g3b3b_read_case
  )
  findings <- gps_diagnostic_bind(lapply(cases, gps_g3b3b_evaluate_case))
  matrix <- gps_g3b3b_case_matrix(findings)
  sensitivity <- gps_g3b3b_sensitivity(cases)
  counterexamples <- gps_g3b3b_counterexamples()
  utils::write.csv(findings, destination$paths[[1L]], row.names = FALSE, na = "")
  utils::write.csv(matrix, destination$paths[[2L]], row.names = FALSE, na = "")
  utils::write.csv(sensitivity, destination$paths[[3L]], row.names = FALSE, na = "")
  utils::write.csv(counterexamples, destination$paths[[4L]], row.names = FALSE, na = "")
  gps_g3b3b_visuals(cases, destination$paths[5:8])
  state_counts <- as.data.frame(table(findings$diagnostic_family, findings$evidence_state))
  summary <- c(
    "# G3B.3B calibration-only diagnostic research",
    "", paste0("Research version: `", GPS_G3B3B_RESEARCH_VERSION, "`"),
    "", paste0("Cases: ", length(cases)), paste0("Diagnostic evidence rows: ", nrow(findings)),
    "", "Evidence states are diagnostic descriptions, not qualification outcomes.",
    "Parameter values are exploratory references and are not selected thresholds.",
    "The calibration cases are selected examples and do not support prevalence, sensitivity or specificity estimates.",
    "", "The independent holdout was not inspected.", "", "## State counts", "",
    paste0("- ", state_counts$Var1, " / ", state_counts$Var2, ": ", state_counts$Freq)
  )
  writeLines(summary, destination$paths[[9L]], useBytes = TRUE)
  input_manifests <- c(
    file.path(stage2c_root, "file_manifest.csv"),
    file.path(supplementary_root, "file_manifest.csv"),
    file.path(accepted_package_root, "file_manifest.csv")
  )
  input_manifest <- data.frame(
    evidence_role = c("STAGE2C_EVIDENCE", "SUPPLEMENTARY_ONSET_EVIDENCE", "ACCEPTED_G3B2A_PACKAGE"),
    manifest_path = normalizePath(input_manifests, winslash = "/", mustWork = TRUE),
    manifest_sha256 = vapply(input_manifests, function(path) {
      digest::digest(path, algo = "sha256", file = TRUE)
    }, character(1)),
    repository_revision = repository_revision,
    research_version = GPS_G3B3B_RESEARCH_VERSION,
    stringsAsFactors = FALSE
  )
  utils::write.csv(input_manifest, destination$paths[[10L]], row.names = FALSE)
  content_paths <- destination$paths[1:10]
  manifest <- data.frame(
    file_name = basename(content_paths),
    sha256 = vapply(content_paths, function(path) digest::digest(path, algo = "sha256", file = TRUE), character(1)),
    research_version = GPS_G3B3B_RESEARCH_VERSION,
    stringsAsFactors = FALSE
  )
  utils::write.csv(manifest, destination$paths[[11L]], row.names = FALSE)
  list(
    output_directory = destination$output_directory, cases = cases,
    findings = findings, case_matrix = matrix, sensitivity = sensitivity,
    counterexamples = counterexamples, input_manifest = input_manifest,
    manifest = manifest
  )
}
