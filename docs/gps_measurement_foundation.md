# GPS measurement foundation

Version: `gps-measurement-foundation-v1`
Status: G3B.3A owner accepted and closed 20 November 2026

`R/quality/gps_measurement_foundation.R` is the reusable, pure measurement
contract. It consumes one activity in source order and returns aligned
observation and consecutive-segment tables. It performs no database access,
sorting, interpolation, repair, diagnosis or qualification.

## Semantics

- Inputs retain exact row order. `source_row`, `source_row_from`, original
  `sample_index` and activity identity retain evidence traceability.
- Coordinates are latitude/longitude in degrees. Syntax is valid only for
  finite latitude in [-90, 90] and longitude in [-180, 180]. Valid syntax says
  nothing about positional credibility.
- Geographic distance is Haversine great-circle distance in metres using the
  IUGG mean Earth radius. Antimeridian pairs follow the short periodic arc.
- Elapsed time is the signed difference in recorded seconds. Positive, zero,
  decreasing and missing/non-finite states remain distinct. Gaps are measured;
  they are not interpreted as continuous movement.
- Exact coordinate repetition is factual. A repeated coordinate with advancing
  recorded time is described as a stationary recorded position; identical
  timestamps do not establish a measured duration.
- Implied geographic speed is metres per second and exists only for valid
  displacement and strictly positive elapsed time. Zero-duration displacement
  is undefined, not infinite or zero.
- Initial bearing is clockwise degrees from north. Coincident positions have no
  direction. Bearing change is the shortest circular difference in [0, 180]
  and is unavailable where either adjacent bearing is unavailable.
- Reported-distance increment is the signed difference in the source cumulative
  distance stream. It is not an independent truth reference.
- Signed discrepancy is geographic minus reported distance in metres. Absolute
  discrepancy is its magnitude. Relative discrepancy uses the greater absolute
  component as denominator; when both are effectively zero (<= 1e-9 m), it is
  exactly zero.
- Arithmetic cumulative signed discrepancy follows source order. At the first
  missing/non-finite segment it and every later cumulative value are unknown;
  the implementation never bridges missing evidence.
- Missing, invalid, undefined and zero values are never silently exchanged.
  Activity start and termination are explicit observation flags.

Numerical comparisons in verification use a tolerance of `1e-8` in the stated
unit. This is a reproducibility tolerance, not a GPS diagnostic threshold.
Cumulative excursions, resets, rolling context, plausibility thresholds and
qualification remain outside this contract.

Compatibility wrappers retain the established profiler and geographic
calibration APIs. Their public legacy segment schema is unchanged.

## Representation and provenance boundary

The foundation measures the representation supplied to it. A coordinate or
reported-distance value in Strava Raw or canonical Silver is not thereby proven
to be an original device-recorded value. The Kingston FIT provenance research
for activity `15562928333` demonstrated that Strava can supply coordinates and
redistribute cumulative distance where the corresponding FIT records contain
missing coordinates and stagnant distance. This does not change any accepted
measurement value: those values remain correct for the representation measured.

Future comparisons, especially cumulative-discrepancy research, must retain the
source representation and distinguish missing original evidence from values
supplied by later processing. Neither FIT nor Strava reported distance is a
geographic ground truth. See the dedicated
[Kingston FIT provenance closure](reviews/gps-fit-provenance-kingston-001.md).

The accepted cross-activity provenance study adds three counterexamples without
changing these semantics. Cannon Street preserves a geographically displaced
trace from FIT with numerically ordinary local measurements; the underground
car-park interruption, disturbance and persistent discrepancy are FIT-native;
and the ordinary-control discrepancy is already present in FIT. Measurement
records must therefore keep **observation provenance** (retained, supplied
downstream, missing or unknown) separate from **positional credibility**.
Neither dimension determines the other. See the
[cross-activity FIT provenance closure](reviews/gps-fit-provenance-cross-activity-001.md).

## Recorded-speed research boundary

The accepted three-way FIT study compared geographic displacement, original FIT
reported-distance increments and endpoint-integrated recorded speed. These are
three representations, not three independently derived measurements or three
independent sources of evidence. Decoded `speed` and `enhanced_speed` were
identical in availability and value in all four recordings and must not be
treated as independent evidence.

Preceding-endpoint, subsequent-endpoint and trapezoidal integration are
alternative research approximations. Missing speed, nonpositive elapsed time,
timer interruption and prolonged unobserved intervals remain unavailable;
accumulation restarts rather than bridging them. The exploratory continuity
limit is not a diagnostic threshold, and no universal integration convention
has been selected. See the
[three-way movement closure](reviews/gps-fit-three-way-measurement-001.md).

## Whole-recording cumulative disagreement

Continuity is not a single flag: observation spacing, logged timer state,
geographic path and comparable measurement support answer different questions.
Neither an absent timer stop nor calculable endpoint displacement proves
continuous observation. Keep across-pause endpoint totals separate from
sequence-local accumulation. See the
[G3B.3C.1 closure record](reviews/gps-cumulative-disagreement-g3b3c1-001.md).

## Local cumulative disagreement and temporal structure

Temporal summaries inherit accepted eligibility and sequence breaks. Exact
zero is a calculated value, not missing support; do not bridge zeros when
counting adjacent nonzero sign changes. Pair-index lags do not fix elapsed time. See the
[G3B.3C.2 closure record](reviews/gps-local-cumulative-disagreement-g3b3c2-001.md).
