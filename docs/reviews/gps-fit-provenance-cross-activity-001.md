# Cross-activity FIT provenance research 001

Date: 2026-11-24

Status: Owner-accepted and closed

Accepted: 2026-11-24

Repository baseline: `5a2ece60201ebaf90651a9ce80b5e18fbdd69a38`

## Evidence and integrity

Canonical immutable packages:

- `~/Documents/Cycling/audits/garmin-fit-strava-provenance-v1-15562928333-2026-11-23/`
- `~/Documents/Cycling/audits/gps-fit-archive-reconnaissance-v1-2026-11-23/`
- `~/Documents/Cycling/audits/gps-fit-cross-activity-provenance-v1-2026-11-24/`

Their 21, 6 and 26 manifest entries respectively verified at closure. Original
FIT hashes also matched their recorded identities. No package or FIT source was
regenerated or modified.

## Accepted findings

Four empirical patterns are established:

1. Kingston (`15562928333`): FIT positions are missing and distance is stagnant
   while Strava supplies positions and redistributes distance, materially
   reshaping the signed-discrepancy trajectory.
2. Cannon Street (`31690375`): observations 87–108 and recovery at 109 are
   preserved from FIT to ordinary rounding precision. Local measurements remain
   numerically ordinary despite geographic displacement. Downstream early-position,
   record and distance changes occur, but the full 77.46 m summary difference is
   unresolved.
3. Underground car park (`1128729284`): the interruption, disturbance and
   recovery are FIT-native. Approximately +98 m accumulated discrepancy persists
   through recovery; interruption and disturbance are separate observations and
   causation is not established.
4. Ordinary control (`44605096`): the isolated 785→786 discrepancy is FIT-native
   during geographically credible movement. Downstream precision changes do not
   create it.

Observation provenance and positional credibility are independent conceptual
dimensions. Neither FIT nor Strava distance is truth. Agreement does not prove
accuracy, disagreement does not prove inaccuracy, cancellation does not prove
recovery, and persistence does not prove continuing disturbance. Four selected
activities do not establish prevalence or device-generation effects.

## G3B.3C direction

The agreed objective is to investigate whether the temporal structure of
cumulative disagreement provides useful additional diagnostic evidence about
the nature and extent of a disturbance. Research may consider magnitude,
persistence, excursion shape, cancellation and boundary behaviour. Cumulative
discrepancy is not a direct GPS-error measure. Detailed methodology, algorithms
and evaluation require a separate commission; G3B.3C has not commenced.

## Retained tooling

- `scripts/audits/reconnoitre_fit_archive_candidates.py` performs bounded,
  CRC-enforced, read-only metadata reconnaissance for explicitly supplied FIT
  files and writes CSV only to standard output.
- `scripts/audits/build_fit_cross_activity_provenance.R` consumes the three
  declared decoded FIT directories and immutable Stage 2C windows, verifies
  manifests and hashes, uses the G3B.3A measurement foundation, and refuses an
  existing output destination.

The reconnaissance script matches its hashed package copy byte-for-byte. The
repository builder differs from its hashed package copy only by removal of a
terminal blank line for repository whitespace hygiene; executable content is
unchanged. Run both from the repository root. They require Python with pinned
`fitdecode==0.11.0`; the builder also requires the repository R environment and
`digest`. The builder's accepted case paths, activity starts, sample bounds and
external audit locations are explicit research inputs. Neither script contains
credentials, database access or writes to FIT sources. They are case-specific
reproducibility tooling, not a FIT ingestion framework.

## Architectural backlog

Logical integration of the external FIT archive is a future nonblocking item:
file inventory and integrity, recording/device metadata, canonical-activity
mapping with confidence and lineage, and read-only research access. The archive
remains outside Git and in place. No ingestion, schema or migration work is
authorised by this closure.
