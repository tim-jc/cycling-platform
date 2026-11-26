# Research only; run from repository root. Inputs are CRC-checked FIT exports.
source("R/quality/gps_measurement_foundation.R")

ratio <- function(a, b) if (is.finite(b) && b != 0) a / b else NA_real_

accumulate_fit <- function(s, eligible) {
  fields <- c("geographic", "reported", "signed", "absolute", "positive", "negative")
  s$sequence <- NA_integer_
  for (f in fields) s[[paste0("cum_", f)]] <- NA_real_
  idx <- which(eligible)
  groups <- split(idx, cumsum(c(TRUE, diff(idx) != 1))[seq_along(idx)])
  for (j in seq_along(groups)) {
    i <- groups[[j]]
    d <- s$signed[i]
    s$sequence[i] <- j
    values <- list(s$geographic[i], s$reported[i], d, abs(d), pmax(d, 0), pmax(-d, 0))
    for (k in seq_along(fields)) s[[paste0("cum_", fields[k])]][i] <- cumsum(values[[k]])
  }
  s
}

summarise_fit <- function(s) {
  d <- s$signed
  a <- sum(abs(d))
  g <- sum(s$geographic)
  r <- sum(s$reported)
  t <- sum(s$seconds)
  top <- sort(abs(d), decreasing = TRUE)
  share <- function(p) ratio(sum(head(top, ceiling(length(top) * p))), a)
  data.frame(pairs = length(d), seconds = t, geographic_m = g, reported_m = r,
             signed_m = sum(d), absolute_m = a, positive_m = sum(pmax(d, 0)),
             negative_m = sum(pmax(-d, 0)), cancellation = 1 - ratio(abs(sum(d)), a),
             top_1pct_share = share(.01), top_5pct_share = share(.05),
             absolute_m_per_pair = ratio(a, length(d)), absolute_m_per_hour = ratio(a * 3600, t),
             absolute_m_per_geographic_km = ratio(a * 1000, g),
             absolute_m_per_reported_km = ratio(a * 1000, r))
}

timer_pauses <- function(events) {
  events <- events[events$event == "timer", ]
  start <- NA_real_
  pauses <- list()
  for (i in seq_len(nrow(events))) {
    t <- as.numeric(as.POSIXct(events$timestamp_utc[i], format = "%Y-%m-%dT%H:%M:%S", tz = "UTC"))
    if (!is.finite(t)) next
    if (events$event_type[i] %in% c("stop", "stop_all") && is.na(start)) start <- t
    if (events$event_type[i] == "start" && !is.na(start)) {
      pauses[[length(pauses) + 1L]] <- c(start, t)
      start <- NA_real_
    }
  }
  if (!is.na(start)) pauses[[length(pauses) + 1L]] <- c(start, Inf)
  pauses
}

measure_fit <- function(r, events, id) {
  m <- measure_gps_track(data.frame(activity_id = id, sample_index = r$fit_record_index,
    latitude = r$latitude_degrees, longitude = r$longitude_degrees,
    time_seconds = r$elapsed_seconds, distance_metres = r$distance_metres))$segments
  timestamp <- as.numeric(as.POSIXct(r$timestamp_utc, format = "%Y-%m-%dT%H:%M:%S", tz = "UTC"))
  paused <- rep(FALSE, nrow(m))
  for (p in timer_pauses(events)) {
    paused <- paused | (is.finite(timestamp[m$source_row_from]) &
      is.finite(timestamp[m$source_row_to]) & timestamp[m$source_row_from] < p[2] &
      timestamp[m$source_row_to] > p[1] & p[2] > p[1])
  }
  s <- data.frame(from = m$from_sample_index, to = m$to_sample_index,
    timestamp_from = r$timestamp_utc[m$source_row_from], timestamp_to = r$timestamp_utc[m$source_row_to],
    elapsed_from = r$elapsed_seconds[m$source_row_from], elapsed_to = r$elapsed_seconds[m$source_row_to],
    seconds = m$elapsed_time_difference_seconds, geographic = m$geographic_displacement_metres,
    reported = m$device_distance_difference_metres, signed = m$gps_device_distance_signed_difference_metres,
    absolute = m$gps_device_distance_absolute_difference_metres,
    invalid_position = !m$from_coordinate_valid | !m$to_coordinate_valid,
    missing_reported = m$reported_distance_status == "MISSING_OR_NONFINITE", reset = m$reported_distance_status == "DECREASING",
    timer_pause = paused)
  s$endpoint_eligible <- is.finite(s$signed) & which_valid_time(s) & !s$reset
  accumulate_fit(s, s$endpoint_eligible & !paused)
}

plot_fit <- function(s, path, focus, title) {
  grDevices::pdf(path, width = 11, height = 9)
  on.exit(grDevices::dev.off())
  graphics::par(mfrow = c(3, 2))
  groups <- split(which(!is.na(s$sequence)), s$sequence[!is.na(s$sequence)])
  for (axis in c("record", "elapsed")) {
    x <- if (axis == "record") s$to else s$elapsed_to / 3600
    x0 <- if (axis == "record") s$from else s$elapsed_from / 3600
    for (fields in list(c("geographic", "reported"), "signed", c("absolute", "positive", "negative"))) {
      y <- s[paste0("cum_", fields)]
      plot(range(x, finite = TRUE), range(c(0, unlist(y)), finite = TRUE), type = "n",
           xlab = if (axis == "record") "FIT observation" else "Elapsed hours",
           ylab = "Sequence-local metres", main = paste(title, paste(fields, collapse = " / ")))
      limits <- range(x[s$from >= focus[1] & s$to <= focus[2]], finite = TRUE)
      if (all(is.finite(limits))) rect(limits[1], par("usr")[3], limits[2], par("usr")[4], col = "grey90", border = NA)
      rug(x[is.na(s$sequence) & is.finite(x)], col = "#aa333377")
      for (i in groups) for (k in seq_along(fields))
        lines(c(x0[i[1]], x[i]), c(0, y[[k]][i]), col = k)
      legend("topleft", fields, col = seq_along(fields), lty = 1, bty = "n", cex = .75)
    }
  }
  d <- s$signed[!is.na(s$sequence)]
  plot(ecdf(d), main = "Signed interval discrepancy", xlab = "Metres")
  plot(ecdf(abs(d)), main = "Absolute interval discrepancy", xlab = "Metres")
}

run_fit <- function(decoded, out, inventory) {
  cases <- read.csv(inventory)
  focus <- list(c(1448, 1477), c(81, 116), c(350, 375), c(775, 795))
  results <- list()
  for (j in seq_len(nrow(cases))) {
    id <- cases$activity_id[j]
    key <- cases$case_key[j]
    path <- file.path(decoded, id)
    r <- read.csv(file.path(path, "fit_records.csv"))
    s <- measure_fit(r, read.csv(file.path(path, "fit_events.csv")), id)
    good <- !is.na(s$sequence)
    f <- s$from >= focus[[j]][1] & s$to <= focus[[j]][2]
    write.csv(s, file.path(out, paste0(key, "_intervals.csv")), row.names = FALSE, na = "")
    seqs <- do.call(rbind, lapply(split(s[good, ], s$sequence[good]), function(v)
      cbind(sequence = v$sequence[1], from = v$from[1], to = tail(v$to, 1),
            min_signed = min(0, v$cum_signed), max_signed = max(0, v$cum_signed),
            range_signed = diff(range(c(0, v$cum_signed))), summarise_fit(v))))
    write.csv(seqs, file.path(out, paste0(key, "_sequences.csv")), row.names = FALSE)
    sets <- list(primary = good, endpoint = s$endpoint_eligible,
      stationary = good & s$geographic == 0, both_distances_positive = good & s$geographic > 0 & s$reported > 0,
      focus = good & f, focus_endpoint = s$endpoint_eligible & f,
      within_1s = good & s$seconds <= 1, over_1s_to_10s = good & s$seconds > 1 & s$seconds <= 10,
      over_10s = good & s$seconds > 10)
    results[[j]] <- do.call(rbind, lapply(names(sets), function(n)
      cbind(case = key, population = n, summarise_fit(s[which(sets[[n]]), ]))))
    coverage <- data.frame(observations = nrow(r), pairs = nrow(s), eligible = sum(good),
      unavailable = sum(!good), sequences = nrow(seqs), elapsed_span_seconds = diff(range(r$elapsed_seconds, na.rm = TRUE)),
      unavailable_positive_seconds = sum(s$seconds[!good & which_valid_time(s)], na.rm = TRUE),
      invalid_position = sum(s$invalid_position), missing_reported = sum(s$missing_reported),
      resets = sum(s$reset), nonpositive_time = sum(s$seconds <= 0, na.rm = TRUE),
      missing_time = sum(!is.finite(s$seconds)), timer_overlap = sum(s$timer_pause),
      missing_positions_observations = sum(!gps_measure_coordinate_valid(r$latitude_degrees, r$longitude_degrees)),
      longest_interval_seconds = max(s$seconds, na.rm = TRUE))
    write.csv(coverage, file.path(out, paste0(key, "_coverage.csv")), row.names = FALSE)
    distributions <- s[good, c("signed", "absolute", "seconds")]
    write.csv(sapply(distributions, quantile, probs = c(0,.01,.25,.5,.75,.95,.99,1)),
              file.path(out, paste0(key, "_quantiles.csv")))
    write.csv(s[f, ], file.path(out, paste0(key, "_focus.csv")), row.names = FALSE, na = "")
    plot_fit(s, file.path(out, paste0(key, "_whole.pdf")), focus[[j]], key)
    # Focus begins with a fresh zero reference rather than inheriting the whole-recording level.
    plot_fit(accumulate_fit(s[f, ], good[f]), file.path(out, paste0(key, "_focus.pdf")), focus[[j]], key)
  }
  write.csv(do.call(rbind, results), file.path(out, "comparison.csv"), row.names = FALSE, na = "")
}

which_valid_time <- function(s) is.finite(s$seconds) & s$seconds > 0
if (sys.nframe() == 0L) do.call(run_fit, as.list(commandArgs(trailingOnly = TRUE)))
