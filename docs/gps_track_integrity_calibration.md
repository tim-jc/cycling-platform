# GPS track-integrity population calibration

Historical commands and findings are preserved here. The [R2 archive
index](reviews/gps-research-tooling-archive-index-001.md) identifies active
profiling and governed extraction workflows and the archived layout to use for
historical prototype, extraction and analysis commands.

This bounded, read-only calibration extends the single-activity GPS integrity
POC to a fixed population. It measures observed distributions; it does not set
corruption, interpolation, Explorer-tile, or country-allocation policy.

## Governed sample definition

Version `gps-track-calibration-v1` has a fixed source cutoff of
`2026-10-29 23:59:59 UTC` and a target of 45 unique activities. The population
must have a Raw `latlng` stream with positive `original_size`, a non-manual
Silver activity, and evidence consistent with a genuine outdoor recording.
Explicit virtual/simulated sport types, a true source `trainer` flag, and known
Zwift/TrainerRoad context are excluded. Missing manual, sport, date, or other
required provenance is classified as unknown and cannot enter the confirmed
population silently.

This is deliberately conservative, but not a universal source-provenance
classifier. Source systems do not provide a single authoritative “real-world
GPS” flag. Any newly identified synthetic-route provenance must be added to a
new, reviewed sample-definition version rather than mutating an existing local
manifest.

The sample consists of:

- three known reference activities;
- two activities from each of 15 rank-quantile chronology/distance cells,
  selecting contrasting sampling-density bands where possible;
- six remaining sampling extremes;
- four activities favouring underrepresented outdoor sport types;
- two activities with the largest elapsed-minus-moving time;
- a deterministic SHA-256-ranked fill when a cohort is short.

Rank quantiles use a stable activity-ID tie break, so tied dates or distances
remain deterministic. If fewer than 45 eligible activities exist, every
eligible activity is selected and the shortfall is explicit in the manifest.

## Generate the authoritative local manifest

The metadata query joins Silver activity metadata to the three indexed Raw
stream rows (`latlng`, `time`, and `distance`). It uses `original_size` and
does not read Raw JSON stream arrays or scan the Silver sample table.

Choose a local path outside the repository:

```sh
Rscript scripts/audits/generate_gps_track_calibration_manifest.R \
  "$HOME/Documents/Cycling/audits/gps_track_calibration_v1_manifest.csv"
```

The generator refuses to overwrite an existing file. That CSV is the
authoritative population for repeat runs; do not silently regenerate it.
It records the version, cutoff, selection timestamp, eligible population size,
cohort/reason, quantile bands, deterministic rank, activity metadata, Raw
stream sizes, and sampling-density measures.

## Run sequential profiling

```sh
Rscript scripts/audits/run_gps_track_calibration.R \
  "$HOME/Documents/Cycling/audits/gps_track_calibration_v1_manifest.csv" \
  "$HOME/Documents/Cycling/audits/gps-track-calibration-v1-results"
```

The runner validates the manifest before connecting. It prints `EXPLAIN` plans
for an ordinary manifest activity and the largest Raw GPS stream, then queries
exactly one activity at a time through the Silver
`(activity_id, sample_index)` primary key. Derived segment data is released
before the next activity. No database writes occur.

The original v1 calibration run wrote four local CSVs:

1. `gps_track_calibration_v1_manifest.csv` — the exact input population;
2. `activity_summary.csv` — metadata, integrity counts, all requested
   distributions, processing state, and per-activity query/profile timings;
3. `segment_distribution_summary.csv` — one activity/metric row with valid and
   missing counts plus min/mean/p50/p90/p95/p99/max;
4. `diagnostic_segments.csv` — bounded inspectable examples.

The subsequent Phase 0B extension added `local_context_diagnostics.csv` to the
runner's output contract. It contains at most 30 candidate observations per
activity with adjacent and bridge evidence. This additive capability does not
make the immutable original four-file snapshot incomplete. Do not regenerate or
overwrite the original evidence to add the later report.

Diagnostics retain approximately three examples per activity/category and are
also capped at 30 rows per category report-wide. Exact known reference segment
identities are always retained; a missing reference pair is emitted explicitly
as `REFERENCE_SEGMENT_MISSING`. The “disagreement within activity p95 speed”
category is an exploratory within-activity ranking, not a universal plausible
speed or corruption threshold. Zero device-distance increments with geographic
movement are kept separately.

Endpoint coordinates are personal location data. Keep the manifest and generated
reports outside version control, and do not paste coordinate-bearing diagnostics
into tickets or committed test fixtures.

If any activity cannot be queried or profiled, the partial CSVs retain an
explicit `FAILED` activity row and the command exits nonzero. Such output must
not be presented as a complete population calibration. Console telemetry reports
activities succeeded/failed, total sample rows, total runtime, the maximum track
size, and the two read-only query plans; per-activity query/profile durations are
retained in `activity_summary.csv`.

## Interpretation and limitations

This sample is stratified and deliberately enriched with known faults and
extremes. It is not a prevalence sample. Counts from it must not be described as
the percentage of all platform activities that are corrupt.

The output supports later review of candidate policies, but this phase defines
no definitive thresholds. In particular:

- a time gap may be a legitimate stop;
- direct Haversine displacement can disagree with travelled device distance;
- activity-relative percentiles are diagnostic ordering tools only;
- individually valid coordinates can still be wrong;
- missing Raw `latlng` activities are excluded from this population rather than
  being treated as valid tracks.

The scripts are unscheduled, read-only research tools. They make no Raw,
Silver, Gold, Admin, schema, validation, notification, or operational changes.

## Phase 0B local-context evidence

Candidate observations are drawn from the existing bounded segment diagnostics
and the longest repeated-coordinate runs. The report retains at most 30 unique
observations per activity. It measures, without classifying:

- previous-to-current and current-to-next Haversine displacement;
- the direct previous-to-next Haversine bridge (useful evidence for an isolated
  excursion followed by a return);
- elapsed time, device-distance increment, and implied geographic speed for
  both adjacent segments;
- inbound/outbound initial bearings and the absolute direction change, only
  when both adjacent displacements are non-zero and coordinates are valid;
- repeated-coordinate run length and elapsed duration.

First and last observations have missing unavailable neighbours. Invalid or
missing endpoints yield missing geometry, and non-positive elapsed time never
produces an implied speed. The bridge does not replace the observed path: it is
local diagnostic evidence only. Geometry cannot prove whether a coordinate was
interpolated, extrapolated, or generated by a device.

## Pooled population calibration

The population runner uses the same eligibility and fixed source cutoff as the
45-activity manifest, but processes every eligible activity (or a deterministic
pilot subset) one at a time. It retains only one activity's samples and segments
plus aggregate counters. It does not retain population-level coordinate rows.

Segments are pooled rather than averaging per-activity percentiles and are
stratified by:

- sport family (`CYCLING`, `RUNNING`, `WALKING_HIKING`, `WATER`, `WINTER`,
  `OTHER`, or `UNKNOWN`);
- activity recording density (`LOW`, `MIDDLE`, `HIGH`), assigned as deterministic
  equal-count rank thirds of samples per elapsed hour;
- observed segment elapsed-time band, including separate `MISSING`, `INVALID`,
  and non-positive bands.

For each of the seven existing segment measures, the output records the exact
segment denominator and separate finite, missing, and non-finite counts. Finite
values are accumulated into fixed-bin exact histograms. Counts are exact for the
processed population, but quantiles inferred from them are only located within
the published bin bounds; open-ended extreme bins provide no finite error bound.
The bin edges are diagnostic resolution, **not qualification thresholds**.

The four population reports are:

- `population_segment_histogram.csv` — exact bin counts by stratum/metric;
- `population_stratum_summary.csv` — denominators and evidence availability;
- `population_activity_execution.csv` — per-activity status and timings;
- `population_failures.csv` — explicit incomplete work.

Run a bounded pilot first:

```sh
Rscript scripts/audits/run_gps_track_population_calibration.R \
  "$HOME/Documents/Cycling/audits/gps-track-population-pilot" 100
```

The command reports a simple linear full-population runtime estimate. Review
activity failures, throughput, the largest activity, and local output size before
requesting approval for the full pass. After approval, omit the limit:

```sh
Rscript scripts/audits/run_gps_track_population_calibration.R \
  "$HOME/Documents/Cycling/audits/gps-track-population-full"
```

Both commands are read-only. A failed activity is retained in the execution and
failure CSVs and makes the command exit nonzero. The stratified 45-activity sample
remains the manual-review set; it must not be used as a prevalence estimate.

## Reference windows and manual labels

Generate the governed starting request file once, then locate the blank current-
source windows by review rather than inventing coordinates or sample indexes:

```sh
Rscript scripts/audits/generate_gps_track_reference_window_requests.R \
  "$HOME/Documents/Cycling/audits/gps-reference-window-requests.csv"

Rscript scripts/audits/run_gps_track_reference_windows.R \
  "$HOME/Documents/Cycling/audits/gps-reference-window-requests.csv" \
  "$HOME/Documents/Cycling/audits/gps-reference-window-results"
```

The original registry-based extractor emits bounded Silver observation context,
segment rows, extraction status, and `manual_label_template.csv`. Observation
and segment rows are separate label grains. Every row begins `UNREVIEWED`; the
only permitted manual values are `ACCEPTED`, `UNCERTAIN`, `REJECTED`, and
`UNREVIEWED`. Provenance, reviewer, review time, and rationale are retained. A
deterministic SHA-256 split assigns whole activities to `CALIBRATION` or
`HOLDOUT`, preventing segments from one activity leaking between partitions.

Later investigations produced supplemental governed windows that verify Raw
`time`, `latlng`, and `distance` arrays positionally against Silver observations
before emitting review evidence. Reviewed-label snapshots merge the applicable
original and supplemental evidence while retaining source provenance and
evidence keys. A historical `WINDOW_NOT_LOCATED` status in the original
registry extraction records that run's outcome; it does not contradict a
subsequently completed supplemental investigation.

### Raw/Silver investigation commands

Three parameterised, read-only commands support new investigations. All output
directories must be outside the repository. They may be new or empty, but the
commands refuse to replace any intended output file and check all collisions
before writing.

Inspect duplicate or non-increasing timestamps, retaining Raw array positions
and the positional Silver comparison:

```sh
Rscript scripts/audits/extract_gps_duplicate_timestamps.R \
  31709557 \
  "$HOME/Documents/Cycling/audits/activity-31709557-duplicate-timestamps-new"
```

The optional third argument changes the number of surrounding observations from
the default of five.

Locate the maximum-displacement and maximum-implied-speed segments with bounded
context and Raw/Silver verification:

```sh
Rscript scripts/audits/extract_gps_extreme_segments.R \
  15562928333 \
  "$HOME/Documents/Cycling/audits/activity-15562928333-extremes-new"
```

This command also accepts an optional context-observation count as its third
argument. It uses neutral `LARGEST_DISPLACEMENT` and `HIGHEST_IMPLIED_SPEED`
case keys by default. To reproduce the original Reading and Kingston evidence
keys exactly, supply both explicit keys after the context value:

```sh
Rscript scripts/audits/extract_gps_extreme_segments.R \
  15562928333 \
  "$HOME/Documents/Cycling/audits/activity-15562928333-extremes-new" \
  5 READING_LARGEST_DISPLACEMENT KINGSTON_HIGHEST_IMPLIED_SPEED
```

Explicit governed windows use a request CSV with these columns:

- `activity_id`;
- unique `case_key` containing letters, digits, underscores, or hyphens;
- `window_from_sample_index` and `window_to_sample_index`;
- optional `focus_from_sample_index` and `focus_to_sample_index`, supplied
  together;
- optional consecutive `focus_segment_from_sample_index` and
  `focus_segment_to_sample_index`, supplied together;
- non-empty `evidence_note`.

Run the request with:

```sh
Rscript scripts/audits/extract_gps_governed_reference_windows.R \
  "$HOME/Documents/Cycling/audits/kingston-window-request.csv" \
  "$HOME/Documents/Cycling/audits/supplemental-reference-windows-new"
```

Each request is written beneath the output directory using its `case_key`. The
Kingston request that reproduces the established window uses activity
`15562928333`, window `1448` through `1477`, focus observations `1453` through
`1472`, and focus segment `1471` to `1472`. Use a new output root; do not point
the command at the immutable 2026-11-06 evidence.

The earlier registry workflow remains the Silver-only cohort extractor. These
commands add Raw-array provenance and require exact Raw/Silver positional
agreement; they do not replace or rewrite the registry's historical status.

The registry marks activities `659466921` and `227124704` as
`HISTORICAL_EVIDENCE_REQUIRED`. Their current Strava-derived data is post-crop;
absence of the former continuation/tunnel anomaly is not profiler failure and
must not be replaced by a fabricated source-faithful fixture. Other cases with
unknown indexes remain `CURRENT_SOURCE_LOOKUP_REQUIRED` until a reviewer records
the bounded window.

## Qualification readiness

The readiness decision is `READY_WITH_CONDITIONS`, based on the completed
population audit and the governed reviewed-label snapshot dated 2026-11-06.
Its 48 reviewed decisions are selected calibration examples, not a
representative prevalence sample.

An offline, non-publishing qualification prototype may compare explainable
candidate classifications with the governed evidence. Numerical qualification
thresholds are not approved. No production qualification policy or Explorer
tile publication is authorised by this decision.

## Stage 1 offline qualification prototype

Stage 1 implements only deterministic structural semantics and the machinery
needed to represent contextual evidence. It classifies observations and
segments independently as `ACCEPTED`, `UNCERTAIN`, or `REJECTED`. An execution
or input-contract failure is never converted to geographic uncertainty.

The version-controlled experimental policy is returned by
`default_gps_qualification_policy()` in
`R/quality/gps_qualification_prototype.R`. Its deterministic rules reject
missing/out-of-range observations, unusable segment endpoints, and movement
over non-positive elapsed time. A stationary duplicate timestamp is retained as
supporting evidence and is not rejected. Contextual acceptance and all
numerical empirical rules remain disabled and carry unapproved `NA` candidate
parameters. Consequently, structurally valid entities without a deterministic
decision normally remain `UNCERTAIN` in this first baseline.

The policy fingerprint is a SHA-256 of its canonical, name-sorted structure.
Decision output also records a feature-contract version, evaluation run ID and
per-entity input signature. Reason rows distinguish determining acceptance,
uncertainty and rejection from supporting diagnostics.

The offline audit runner takes an evidence manifest, the immutable reviewed
label snapshot, and a new external output directory:

```sh
Rscript scripts/audits/run_gps_qualification_prototype.R \
  "$HOME/Documents/Cycling/audits/gps-qualification-input-manifest.csv" \
  "$HOME/Documents/Cycling/audits/gps-reference-window-results/manual_label_reviewed_2026-11-06.csv" \
  "$HOME/Documents/Cycling/audits/gps-qualification-stage1-new"
```

The input manifest contains one `observation_path,segment_path` pair per
governed evidence source. An optional `case_key` filters a multi-case source to
one governed case. Inputs and the label snapshot are hashed into the run
manifest. Output is refused inside the repository, inside an input/evidence
directory, or wherever any intended output filename already exists. The runner
does not connect to MariaDB or publish to Gold, Reference, Admin, Explorer tiles
or any governed evidence location.

Evaluation scores only reviewed rows, keeps `UNREVIEWED` rows in the coverage
report, separates observations from segments and CALIBRATION from HOLDOUT, and
reports the individual HOLDOUT cases. The three reviewed HOLDOUT rows do not
support a statistically reliable holdout-performance claim. Empirical rule
calibration and Explorer tile eligibility remain explicitly deferred.

## Stage 2B contextual evidence extraction

Stage 2B Batch 1 is a CALIBRATION-only evidence exercise. It preserves each
governed Raw/Silver reference window and adds separately versioned experimental
context summaries for three and five segments on either side of the approved
focus. These summaries are diagnostics only: they contain no `coherent` or
`credible` classification and introduce no qualification threshold.

The Batch 1 runner accepts an approved governed-window request CSV, the existing
segment diagnostic artifact, the existing activity manifest, and a fresh
external output directory:

```sh
Rscript scripts/audits/extract_gps_qualification_batch1.R \
  "$HOME/Documents/Cycling/audits/gps-stage2b-batch1-requests.csv" \
  "$HOME/Documents/Cycling/audits/gps-track-calibration-v1-results/diagnostic_segments.csv" \
  "$HOME/Documents/Cycling/audits/gps-track-calibration-v1-results/gps_track_calibration_v1_manifest.csv" \
  "$HOME/Documents/Cycling/audits/gps-qualification-stage2b-batch1-new"
```

Before connecting, the runner verifies the case keys, activity IDs, exact focus
segments, CALIBRATION partitions, recorded sample counts, and every intended
output path. It refuses repository-local output and all collisions. All source
retrieval uses the existing parameterised Raw/Silver reader; positional
disagreement or a missing requested sample stops the batch before publication.

Each case contains the seven governed evidence files plus experimental
observation context, experimental segment context, source-context completeness,
and a five-row manual-review worksheet. The worksheet begins entirely
`UNREVIEWED`; a nonexistent adjacent segment at a true activity boundary is
`NOT_APPLICABLE`. Root manifests record versions, source validation, commit and
file hashes. The current Raw/Silver stream contracts do not prove whether device
distance is independently measured or GPS-derived, so provenance is recorded as
`UNKNOWN` unless a future governed source contract supplies that evidence.

## G3B.1 research reconciliation and acceptance

G3B.1 was accepted and closed by the owner on 18 November 2026. The original
Stage 2B worksheets remain immutable. Twelve owner visual reviews, recovered
from the dedicated geospatial development conversation, were reconciled against
the exact Stage 2B evidence keys in an external, versioned research package.

The accepted reconciliation contains 48 confirmed research decisions: 17
`ACCEPTED`, 13 `UNCERTAIN`, and 18 `REJECTED`. Six accepted decisions remain
explicitly conditional: observations 1 and 2 and segment 1 to 2 for activity
`31722499`, and observations 211 and 212 and segment 211 to 212 for activity
`989877988`. Their conditions remain part of the evidence and are not equivalent
to unconditional governed labels. Twenty-two adjacent evidence rows for which no
owner decision was recovered remain unreviewed.

Contextual findings, including the extended acquisition episode for activity
`31690375`, remain distinct from observation and segment labels. The governed
`manual_label_reviewed_2026-11-06.csv` snapshot was not modified, and the
confirmed reconciliation is not production qualification policy.

The original batch request registry was created at
`/private/tmp/gps-stage2b-batch1-requests.csv` and is no longer present. Its
recorded SHA-256 is
`8949fd1260d53bd0ae84280dde78d960fb98894d716ee4153857906485b7d825`.
Per-case requests, extracted evidence and recorded output hashes remain intact;
the absent batch input remains a historical reproducibility limitation.

## G3B.2 / Stage 2C next investigation

G3B.2 is the next bounded research slice. It will retain fixed 30-observation
context windows as standard descriptive comparisons and add complete episode
context where owner review indicates a longer disturbance. Activity `31690375`
must include the full initial acquisition episode and sufficient subsequent
observations to examine sustained credible recovery. Ordinary-movement and
stationary controls remain required, and the existing holdout must not be used
for development.

Reviewed sample boundaries are contextual evidence, not general qualification
thresholds. G3B.2 does not by itself authorise new rules, a governed label
snapshot, production classification, geographic backfill or G3A changes.

### Stage 2C extraction-readiness contract

The proposed versioned request registry is stored outside the repository at
`gps-qualification-stage2c-request-registry-v1-2026-11-18`. It contains twelve
standard 30-observation requests and three complete episodes: activity
`31690375` samples 1-139, the established Kingston window for activity
`15562928333` samples 1448-1477, and activity `158147957` samples 1008-1015.
Every request records its source-evidence path and SHA-256, repository revision,
calibration partition, original focus references and overlap group. The two
activity-`31690375` focus segments are explicitly members of one acquisition
episode. No holdout activity is present.

`R/quality/extract_gps_episode_context.R` adds source-faithful descriptive
observations and segments, strict cumulative distance series, repeated-position
and timestamp indicators, direction changes, and three-, five-, fifteen- and
thirty-observation context. Missing measurements remain missing; cumulative
series stop when their required input becomes incomplete rather than silently
skipping gaps. GPS/device-distance agreement remains descriptive because device
distance provenance is unresolved.

Complete episodes additionally produce a sample-indexed track image and aligned
chronological measurement image. Observation, segment, episode-boundary and
contextual-finding review worksheets are separate. Every new review field starts
`UNREVIEWED`; confirmed G3B.1 research decisions are referenced as prior evidence
without being copied into the new manual-label field. Overlapping request windows
are consolidated by exact evidence key and contradictory duplicates fail.

The extraction command is intentionally gated and must not be run until the
owner separately authorises read-only production access:

```sh
Rscript scripts/audits/extract_gps_qualification_stage2c.R \
  "$HOME/Documents/Cycling/audits/gps-qualification-stage2c-request-registry-v1-2026-11-18/stage2c_request_registry.csv" \
  "$HOME/Documents/Cycling/audits/gps-track-calibration-v1-results/gps_track_calibration_v1_manifest.csv" \
  "$HOME/Documents/Cycling/audits/gps-qualification-stage2b-owner-review-reconciliation-v1-2026-11-18/confirmed_owner_review_reconciliation_v1.csv" \
  "$HOME/Documents/Cycling/audits/gps-qualification-stage2b-owner-review-reconciliation-v1-2026-11-18/confirmed_contextual_findings_v1.csv" \
  "$HOME/Documents/Cycling/audits/gps-qualification-stage2c-evidence-new" \
  --execute-authorised-read-only
```

The command validates the complete registry, hashes and destinations before
opening the read-only connection. It publishes nothing to Platform schemas and
refuses output collisions or repository-local evidence destinations.

The read-only database connection is owned by a function-scoped lifecycle and is
closed on successful extraction or failure before local evidence publication
continues. Episode plots likewise own and close their explicit PNG devices on
success or failure; they must not create an implicit repository `Rplots.pdf`.

## G3B.2A scientific evidence reconciliation

G3B.2A reconciles the owner-led review from 18-19 November 2026 without changing
the governed label snapshot or any Stage 2B/2C evidence. The versioned external
package is
`gps-qualification-stage2ca-scientific-reconciliation-v1-2026-11-20`.
It preserves all 70 prior reconciliation rows, links four superseding observation
decisions for activity `158147957`, records six satisfied geographic-credibility
conditions, and reopens three observations plus seven connecting segments without
inventing replacement labels. Twenty-two previously undecided rows remain
unreviewed.

Contextual ranges and disturbance/recovery milestones are separate from the
decision ledger and never create individual labels. The scientific vocabulary is:

- **geographic distance**: distance calculated between successive recorded
  coordinates;
- **reported distance**: incremental distance derived from the source-reported
  cumulative-distance stream.

Reported distance is not assumed to be independent of GPS or to be a gold
standard. Agreement describes measurement consistency, not necessarily positional
accuracy; disagreement describes measurement inconsistency, not necessarily
positional error. Positional credibility, temporal continuity, measurement
consistency, kinematic plausibility and contextual credibility remain separate
research dimensions.

The supplementary office-onset request for activity `31856627` covers samples
5327-5387, focuses on the last definitely reliable sample 5357 and onset segment
5357-5358, and overlaps existing Stage 2C evidence at samples 5362-5387. It is
calibration-only and has not been executed. After separately authorised
extraction, `validate_stage2ca_supplementary_overlap()` must demonstrate exact
agreement for 26 observations and 25 segments before the evidence is accepted.

G3B.2A was owner-accepted and closed on 20 November 2026. The final versioned
package is
`gps-qualification-stage2ca-scientific-reconciliation-v2-2026-11-20`.
It verifies the accepted supplementary samples 5327-5387, closes all ten reopened
activity-`158147957` decisions, retains the two activity-`31690375` focus
assessments, and accounts for all 15 Stage 2C requests plus the supplementary
request. Unreviewed individual evidence remains unreviewed. Every decision remains
non-governed research evidence.

The supplementary onset measurements do not reveal a compelling numerical
boundary signature. Segment 5357-5358 has an `11.4618908°` calculated bearing
change; the owner's approximately 90-degree physical route turn and approximately
45-degree wider trace turn are contextual geographic assessments and are not the
same measurement. This reinforces that plausible kinematics can coexist with
positional divergence and that anomaly detection does not establish episode
boundaries.

Future source-level cropping of an activity must invalidate and regenerate its
derived geographic evidence, including lifetime tile visitation consequences.
No source crop is authorised by this research milestone. G3B.2B diagnostic
synthesis is next, but this closure does not authorise its commencement or any
qualification rule, threshold, governed snapshot or production classification.

## G3B.2B scientific diagnostic methodology

G3B.2B formalises the owner-approved scientific method without implementing a
diagnostic or qualification algorithm. The authoritative design is the
[GPS qualification scientific methodology](gps_qualification_scientific_methodology.md),
supported by the [evidence traceability matrix](gps_qualification_evidence_traceability.md),
[diagnostic candidate catalogue](gps_diagnostic_candidate_catalogue.md) and
[proposed G3B.3 research plan](gps_qualification_g3b3_research_plan.md).

The methodology keeps measurements, diagnostic interpretations and qualification
separate; rejects a composite quality score; preserves independent observation
and segment outcomes; and establishes continuous reactive, prospective and
positive-evidence validation. It defines conceptual explainability, traceability,
versioning, reproducibility and invalidation requirements without selecting a
physical schema, threshold or production policy. G3B.2B was owner-accepted and
closed on 20 November 2026; that acceptance does not authorise G3B.3A.

G3B.3A measurement consolidation was subsequently commissioned, implemented,
owner-accepted and closed on 20 November 2026. Its pure measurement contract and
explicit semantics are
documented in [GPS measurement foundation](gps_measurement_foundation.md), with
the pre-implementation inventory in
[GPS measurement capability inventory](gps_measurement_capability_inventory.md).
The owner explicitly accepted undefined bearing for coincident positions.

G3B.3B independent diagnostic research was commissioned on 22 November 2026.
Five versioned families now describe spatiotemporal, repetition, implied-movement,
directional-sequence and local distance-consistency evidence using the accepted
G3B.3A measurements. Their evidence states are not qualification outcomes and
their explicit parameter grid is exploratory. Sixteen calibration windows were
evaluated without inspecting the holdout. The implementation and external
research package were owner-accepted and G3B.3B was closed on 22 November 2026.
No diagnostic threshold, qualification rule or operational classification was
approved in G3B.3B.

## Kingston FIT provenance investigation

The 23 November 2026 read-only provenance investigation compared the archived
Garmin FIT recording for activity `15562928333` with 42 previously extracted,
immutable Strava Raw/Silver correspondence rows. The canonical evidence package
is external and versioned:

`~/Documents/Cycling/audits/garmin-fit-strava-provenance-v1-15562928333-2026-11-23/`

The FIT and Strava activity correspond with very high confidence through exact
start time, Edge 830 device provenance, 52,681-record/sample count and separated
timestamp/geographic matches. The FIT has no Strava activity identifier.

FIT records 1460-1470 contain no geographic coordinates and retain constant
cumulative distance. Strava supplies coordinates and increasing cumulative
distance through the interval. Consequently, the accepted Strava Raw/Silver
`-44.457 m` excursion and subsequent `+45.942 m` change do not occur in the same
form in FIT. FIT segment 1471-1472 is `10.581 m` geographic versus `10.57 m`
reported distance; the Strava representation is `56.542 m` versus `10.6 m`.
Routine matched coordinates differ only at the observed six-decimal
representation scale, and Raw agrees with Silver in all inspected evidence.

These are representation facts, not a finding that either reported-distance
source is ground truth. The exact Strava processing algorithm is unknown,
arithmetic cancellation does not prove recovery, only 42 correspondence rows
were inspected, and live full-stream MariaDB comparison was unavailable. The
original FIT archive is not available for every activity. Existing accepted
measurement results remain valid for the representation they measured.

## Cross-activity FIT provenance closure

The owner accepted and closed the bounded archive reconnaissance and three-case
comparison on 24 November 2026. Canonical external evidence is preserved at:

`~/Documents/Cycling/audits/gps-fit-cross-activity-provenance-v1-2026-11-24/`

Together with Kingston, the studies demonstrate downstream-supplied positions
and reshaped discrepancy in Kingston; FIT-native displacement with ordinary
measurements in Cannon Street (`31690375`); a FIT-native interruption,
disturbance and discrepancy that persists through recovery in `1128729284`; and
a FIT-native isolated discrepancy during credible ordinary movement in
`44605096`.

Observation provenance and positional credibility remain separate. Neither
reported-distance representation is ground truth; agreement is not accuracy,
disagreement is not positional error, cancellation is not recovery, and
persistence is not continuing disturbance. The selected cases establish
possibilities, not prevalence or device-generation effects. No label,
qualification policy or accepted measurement changed.

The owner-approved research direction divides G3B.3 into seven independently
commissioned and accepted increments: measurement consolidation, independent
diagnostics, cumulative discrepancy research, multi-scale contextual analysis,
diagnostic episode modelling, cross-diagnostic synthesis and independent
evaluation subject to evidence partitioning. Measurement work begins with an
inventory of existing capabilities. The existing holdout remains sealed, and
independent diagnostic evaluation must not consume evidence reserved for later
qualification-policy evaluation.

## Three-way FIT movement measurement closure

The owner accepted the bounded three-way movement investigation on 25 November
2026. Its immutable evidence package is preserved at:

`~/Documents/Cycling/audits/gps-fit-three-way-measurement-v1-2026-11-25/`

The investigation compared geographic displacement, FIT reported-distance
increments and distance estimated from FIT recorded speed under preceding,
subsequent and trapezoidal endpoint conventions. These are three
representations, not three established independent measurements or sources of
evidence. Speed and enhanced speed were the same representation in the four
recordings, and the three pairwise signed differences are algebraically
dependent.

Kingston FIT records 1460-1470 have neither position nor recorded speed while
reported distance is stagnant, so speed supplies no missing movement evidence.
Cannon Street retains close three-way numerical agreement through known
geographic displacement. The car-park 91-second interval and prolonged timer
interruption are ineligible for speed integration, without invalidating the
separately observed geographic and reported-distance measurements. At ordinary
control observations 785-786, all three speed estimates are closer to
geographic than reported distance, but do not arbitrate truth.

No universal integration convention or continuity threshold was established.
Recorded speed may provide contextual evidence about movement, availability and
contradictions, but does not establish geographic accuracy or reconstruct
missing positions. G3B.3C remains separately governed cumulative-discrepancy
research; speed context is optional only when its provenance, convention and
common interval support are explicit.

## Whole-recording cumulative disagreement

G3B.3C.1 was owner-accepted and closed on 26 November 2026. The four complete
FIT recordings provide numerical context, not geographically validated
background behaviour. The Reading and car-park clarifications are retained
in the closure record without modifying the immutable package. See the
[G3B.3C.1 closure record](reviews/gps-cumulative-disagreement-g3b3c1-001.md).

## Local cumulative disagreement and temporal structure

G3B.3C.2 was owner-accepted and closed on 26 November 2026. The focused
Kingston, Reading, Cannon Street, car-park and ordinary-control results and
the Kingston exact-zero narrative erratum are documented without changing
evidence or geographic assessments. See the
[G3B.3C.2 closure record](reviews/gps-local-cumulative-disagreement-g3b3c2-001.md).
