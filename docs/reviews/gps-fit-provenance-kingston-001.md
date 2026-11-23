# Kingston Garmin FIT / Strava provenance research 001

Date: 2026-11-23

Status: Owner-accepted and closed

Accepted: 2026-11-23

Activity: Strava `15562928333`

## Evidence and integrity

Canonical evidence package:

`~/Documents/Cycling/audits/garmin-fit-strava-provenance-v1-15562928333-2026-11-23/`

All 21 package-manifest entries verified on 23 November 2026. The immutable FIT
source is 2,044,851 bytes with SHA-256
`8cdbbfdb7583e602f71c396048de0d688af5235261dd48e9c4f3e4b2742f75d4`.
The investigation used the package's full decoded FIT records and 42 immutable
Raw/Silver correspondence rows. A live complete MariaDB comparison was
unavailable and no production access is part of this closure.

## Direct observations

- FIT and Strava identity correspondence is very high confidence: exact start
  time, Garmin Edge 830 provenance, 52,681 records/samples and separated
  timestamp/geographic matches agree. The FIT contains no Strava identifier.
- FIT records 1460-1470 lack coordinates. Strava supplies coordinates through
  the interval; they are not directly recorded Garmin GPS observations.
- FIT cumulative distance is constant across those records while Strava's
  cumulative distance increases.
- FIT 1471-1472 is `10.581 m` geographic versus `10.57 m` reported distance.
- Strava Raw/Silver 1459-1471 accumulates `56.543 m` geographic versus `101.0 m`
  reported distance (`-44.457 m`), followed by `56.542 m` versus `10.6 m`
  (`+45.942 m`) at 1471-1472.
- Routine retained coordinates differ at the observed six-decimal rounding
  scale. Raw and Silver agree throughout the inspected evidence.

## Interpretation, hypotheses and unknowns

The evidence establishes that Strava processing can create or materially
reshape geographic-versus-reported discrepancy patterns. It does not identify
which representation is correct and neither reported-distance stream is ground
truth. Arithmetic cancellation does not establish positional recovery.

Separate per-stream reconstruction or different reconstruction anchors are
plausible hypotheses, not established algorithms. Garmin distance generation,
Strava processing details and prevalence across activities remain unknown. The
single activity cannot establish prevalence, and original FIT archives do not
exist for every activity.

## Reproducibility tooling

- `scripts/audits/decode_fit_measurement_provenance.py` is a read-only FIT
  decoder using pinned `fitdecode==0.11.0` with CRC checking. It refuses an
  existing output directory and never modifies its source.
- `scripts/audits/build_fit_strava_measurement_provenance.R` consumes decoded
  evidence and declared immutable CSV inputs, reuses the accepted G3B.3A
  measurement foundation, verifies hashes and refuses an existing destination.
- Run both from the repository root. Inputs and outputs are supplied as command
  arguments; neither script contains credentials or database access.
- The private evidence contains FIT device serial metadata and must remain in
  the private audit location. This is device provenance, not a credential.

The tooling is deliberately activity-specific research support, not a general
FIT ingestion framework. Reproduction requires the archived FIT and immutable
external evidence inputs; it does not require production access.

## G3B.3C constraint

Future cumulative-discrepancy research must preserve representation provenance,
missing-source evidence and reconstruction boundaries. FIT-native and
Strava-derived measurements are separate representations where both exist.
Previously accepted numerical findings are unchanged and remain valid for the
representation measured. This closure does not authorise G3B.3C.
