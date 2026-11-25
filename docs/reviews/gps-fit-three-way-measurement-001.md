# Three-way FIT movement measurement research 001

Date: 25 November 2026

Repository baseline: `49ef3f8bade0058dc5a9b85d4c9eb0974e5c6690`

Status: Owner-accepted and closed

## Scope and evidence

This record closes the read-only comparison of geographic displacement, FIT
reported distance and recorded-speed integration across four accepted
calibration activities. It introduces no production behaviour, threshold,
qualification decision or database dependency.

The investigation preserved and verified these immutable external packages:

- `~/Documents/Cycling/audits/garmin-fit-strava-provenance-v1-15562928333-2026-11-23/`
  (21 manifest entries)
- `~/Documents/Cycling/audits/gps-fit-archive-reconnaissance-v1-2026-11-23/`
  (6 manifest entries)
- `~/Documents/Cycling/audits/gps-fit-cross-activity-provenance-v1-2026-11-24/`
  (26 manifest entries)
- `~/Documents/Cycling/audits/gps-fit-three-way-measurement-v1-2026-11-25/`
  (41 manifest entries)

The external research report, tables and plots remain the canonical detailed
evidence. No evidence package or original FIT recording was regenerated or
modified during closure.

## Accepted scientific findings

- **Kingston:** FIT records 1460-1470 contain neither geographic position nor
  recorded speed, while cumulative reported distance remains stagnant. Speed
  cannot corroborate the downstream Strava-supplied trajectory. Simultaneous
  unavailability is compatible with shared availability or processing
  dependencies, but does not establish a mechanism.
- **Cannon Street:** geographic distance, reported distance and integrated
  speed agree relatively closely through the known displaced interval. Speed
  provides no compelling onset or recovery signature. This is a direct
  counterexample to treating three-way consistency as positional credibility.
- **Underground car park:** speed cannot establish movement through the
  prolonged interruption or the ineligible 91-second interval. Geographic
  versus reported-distance discrepancy persists through geographic recovery.
  Integration ineligibility does not invalidate those separately supported
  measurements.
- **Ordinary movement control:** for FIT observations 785-786, preceding,
  subsequent and trapezoidal estimates are all closer to geographic distance
  than reported distance. This is incremental context, not truth arbitration;
  an eight-second interval remains sensitive to endpoint approximation.

The investigation establishes three measurement representations. It does not
establish three independently derived measurements or three independent sources
of evidence. Recorded speed is not an exact derivative of reported distance
under the tested conventions, but shared estimators, filtering, sensor fusion,
internal sampling and temporal alignment remain plausible. Speed and enhanced
speed are not independent representations in these files. Pairwise signed
differences are algebraically dependent, so majority-vote arbitration is not
scientifically justified.

## Integration and continuity contract

The research retained three explicit approximations: preceding endpoint speed
times elapsed time, subsequent endpoint speed times elapsed time, and mean
endpoint speed times elapsed time (trapezoidal integration). None is a
universally preferred model of device processing.

An interval is eligible only when it has positive elapsed time, both required
speed values, no intervening timer boundary and ordinary recording continuity.
The primary exploratory continuity limit was 30 seconds, with 10- and 60-second
sensitivity comparisons. These values are research parameters, not diagnostic
or qualification thresholds. Missing and ineligible estimates remain missing,
and cumulative comparisons restart after a support break rather than bridging
it.

The car-park 91-second interval was excluded because two endpoint speeds do not
observe movement throughout that prolonged interval. Exclusion means that a
speed-derived estimate is unavailable; it says nothing by itself about endpoint
credibility, geographic qualification or the validity of the geographic and
reported-distance measurements.

## Retained research tooling

- `scripts/audits/decode_fit_three_way_measurement.py` validates FIT structure
  and CRCs, reads source files without mutation, and refuses an existing output
  destination.
- `scripts/audits/build_fit_three_way_measurement.R` verifies pinned source
  hashes, consumes decoded evidence, performs no database access and refuses to
  overwrite an existing package.
- `scripts/audits/fit_three_way_measurement_functions.R` contains pure
  research-only integration, eligibility and comparison helpers.
- `tests/testthat/test-fit-three-way-measurement.R` supplies independently
  understandable synthetic checks for integration, missingness, duplicate time
  and interruption boundaries.

Reproduction requires Python with `fitdecode==0.11.0`, R with `digest`, and the
accepted repository GPS measurement foundation. These tools remain separate
from production ingestion and diagnostic policy.

## Backlog and subsequent research

A discrete backlog item now requires characterisation of operational Strava
speed lineage, availability, smoothing, redistribution and temporal alignment
before speed-derived evidence can enter operational GPS qualification policy.
That investigation is not a prerequisite for G3B.3C.

G3B.3C retains its accepted question: whether the temporal structure of
cumulative disagreement adds evidence about disturbance nature and extent.
Speed context may be considered only with established provenance, explicit
integration convention and common interval eligibility; it is not required.
Accumulated discrepancy level, active accumulation, arithmetic cancellation,
positional disturbance and geographic recovery remain distinct concepts.

No holdout evidence was inspected, and G3B.3C has not commenced.
