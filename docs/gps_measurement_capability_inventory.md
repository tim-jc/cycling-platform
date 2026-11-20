# GPS measurement capability inventory

Date: 2026-11-20
Milestone: G3B.3A

This inventory preceded G3B.3A implementation. It concerns measurements, not
diagnostic or qualification policy.

| Capability | Existing implementation | Grain / units | Existing consumers and tests | Missing and edge behaviour | Decision |
|---|---|---|---|---|---|
| Coordinate validity | `track_coordinate_is_valid()` in `R/quality/profile_activity_track_integrity.R` | Observation; WGS84 degrees | Track profiler, calibration and qualification tools; track-integrity tests | Explicit non-finite and latitude/longitude bounds | Consolidate behind the pure foundation; retain wrapper |
| Geographic distance | `haversine_distance_metres()` in the track profiler | Consecutive observation pair; metres; IUGG mean radius 6,371,008.8 m | All segment evidence and Stage 2C extracts | Missing for invalid endpoints; antimeridian works through periodic trigonometry | Direct reuse behind compatibility wrapper |
| Elapsed and reported-distance differences | Inline in `profile_activity_track_integrity()` | Consecutive pair; seconds and metres | All governed reference windows | Existing consumers preserve zero and negative differences; non-finite input yields non-finite output | Consolidate and add explicit state columns |
| Implied speed and discrepancies | Inline in track profiler | Segment; m/s, metres, unitless relative discrepancy | Calibration, qualification prototype and Stage 2C | Speed requires positive elapsed time; discrepancies require both distances | Consolidate without changing legacy columns |
| Geographic bearing | `geographic_initial_bearing_degrees()` in `R/quality/profile_geographic_calibration_evidence.R` | Segment; degrees clockwise from north | Local context, batch and episode tools | Existing raw function returns zero for coincident points; consumers already mask degenerate segments | Consolidate with explicit undefined bearing for coincident points; retain wrapper for non-degenerate use |
| Circular bearing change | `geographic_absolute_bearing_change_degrees()` | Adjacent segments; degrees in [0,180] | Context summaries and Stage 2C | Undefined when either bearing is unavailable | Direct reuse behind wrapper |
| Repeated coordinates and runs | Exact pair comparison in profiler and `repeated_coordinate_run_evidence()` | Segment and observation run | Calibration evidence | Repetition is factual evidence, not stationary-duration proof | Pair flag consolidated; run analysis remains research-specific |
| Strict arithmetic accumulation | `gps_strict_cumulative()` in `R/quality/extract_gps_episode_context.R` | Ordered segments; metres | Stage 2C descriptive evidence | Does not bridge missing evidence; all later cumulative values remain unknown | Consolidate; excursions/resets remain excluded until G3B.3C |
| Multi-scale context | `gps_stage2c_multiscale_context()` and related helpers | Research windows | Stage 2C evidence packages | Descriptive, dependent on request bounds | Retain as research-specific |
| Qualification candidate flags | `R/quality/gps_qualification_prototype.R` | Observation and segment | Prototype tests only | Threshold- and policy-dependent | Retain separately; not a measurement foundation concern |
| Scientific finding summaries | `build_stage2ca_quantitative_verification()` | Finding-specific ranges and summaries | Accepted G3B.2A reconciliation | Context-specific selections and owner claims | Retain as research-specific summarisation |

The duplicated arithmetic was semantically equivalent for the immutable Stage
2C evidence. The one explicit correction is that a coincident coordinate pair
now has undefined bearing rather than an arbitrary zero-degree bearing; existing
consumers already masked such degenerate segments. G3B.3A removes duplicate
primitive implementations while leaving request selection, episode summaries,
labels and policy untouched.
