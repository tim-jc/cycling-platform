# GPS measurement consolidation G3B.3A 001

Date: 2026-11-20
Status: Owner accepted and closed 20 November 2026

## Baseline

- HEAD at commencement: `ecae8295c997cf338046252d19734f9ff7867bbc`.
- G3B.2B was owner-accepted, closed and committed.
- The accepted G3B.2A v2 package was verified without modification.
- No production, network, database or holdout access occurred.

## Implementation

The pre-implementation inventory found sound primitives distributed across the
track profiler, calibration evidence, episode extraction and scientific
reconciliation. G3B.3A consolidates those primitives in
`R/quality/gps_measurement_foundation.R`; established APIs remain wrappers and
their consumers retain their schemas.

The contract distinguishes positive, zero, decreasing and missing temporal and
reported-distance evidence; coordinate syntax from credibility; stationary
recorded positions from duplicate observations; and undefined speed/direction
from zero. Strict accumulation never bridges missing segments. No threshold,
diagnosis or qualification is introduced.

## Empirical reproduction

All 16 immutable evidence windows (15 Stage 2C plus the supplementary office
onset) were recalculated. Observation and segment keys aligned exactly. Across
the 11 comparable primitive fields, the maximum absolute numerical difference
was `5.115908e-13`, below the `1e-8` reproducibility tolerance.

All 54 accepted quantitative findings were regenerated key-for-key:

- 25 depend directly on consolidated primitive measurements;
- 27 use the retained research-specific range or summary logic;
- 2 are contextual owner assessments that the GPS evidence cannot calculate.

All 54 reproduced their accepted value and verification status. No evidence or
accepted finding was edited. The per-finding result, difference, tolerance and
dependency classification are retained in
`gps-measurement-g3b3a-quantitative-reproduction.md`.

## Verification

- All 24 accepted G3B.2A input/output manifest hashes passed.
- The focused measurement, calibration, extraction, prototype and scientific
  reconciliation suites passed without warnings.
- Repository smoke checks, R parse checks and `git diff --check` passed.
- The full suite completed with four known baseline failures: two mutable
  Explorer checkout pin checks and two legacy test-bootstrap failures where
  `legacy_running_execution_targets()` is not loaded. No G3B.3A test failed.
- Original evidence, governed labels and holdout material remain unchanged; the
  holdout was not inspected.

## Boundaries and follow-on work

The foundation does not detect anomalies, model episodes, select parameters,
inspect holdout evidence or establish qualification policy. The owner formally
accepted G3B.3A, including the corrected undefined bearing for coincident
positions, and closed the milestone on 20 November 2026. G3B.3B remains a
separately authorised increment and has not commenced.
