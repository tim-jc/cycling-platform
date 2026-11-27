# Backlog and Roadmap

## Governance

Planning is organised around outcome-based milestones.

The stable platform foundation, first reusable Gold analytical objects, and
replacement of the frozen legacy scraper are established. Further work should
extend this baseline through explicit governed products rather than reopening
the core architecture.

`cycling-platform` owns ingestion, Raw, Reference, Silver, Gold, operational
automation, monitoring, and data quality. `cycling-analytics` owns dashboards,
reports, exploratory analysis, and reusable analytical functions.
`cycling-mcp` is a separate peer read-only consumer and owns MCP/coaching
behaviour rather than embedding it in this repository.

The scraper is frozen. It is now a reference implementation and migration
source only.

Do not treat experimental ingestion paths as production-ready until they have
been backfilled, rerun idempotently, monitored, and validated against dashboard
or analysis needs.

## Current Baseline

### Raw Layer

Implemented:

* Strava activities
* Strava activity details
* Strava activity streams
* Strava activity laps
* Strava gear observations and resolution
* Google/Fitbit heart-rate raw response ingestion
* Google/Fitbit sleep raw ingestion
* Google Health daily resting heart-rate Raw ingestion
* Google Health daily heart-rate-variability Raw ingestion
* Google Health daily respiratory-rate Raw ingestion

Status:

* Strava activities, details, streams, and laps are complete.
* Google Health/Fitbit Raw ingestion is implemented for the current observed
  health endpoints. These entities remain in Raw observation; health Silver and
  Gold transforms remain future work.

### Silver Layer

Implemented:

* `silver.activities`
* `silver.activity_streams`
* transform run and batch logging for silver activities and streams
* local R-side silver stream backfill for Mac-to-Pi recovery

Status:

* `silver.activities` is complete.
* `silver.activity_streams` is complete following local repair/backfill.
* `silver.gear` is implemented. Production deployment and a successful
  scheduled run were reported by the owner; repository inspection cannot
  independently verify production state.
* Coastal project is fully migrated to `cycling-platform`, complete, and no
  longer depends on the legacy scraper database.
* `cycling-analytics` has been created as an empty replacement project for the
  frozen legacy scraper.

### Operations

Implemented:

* ETL run and entity logging
* transform run and batch logging
* backup runbook and `mysqldump` script
* local smoke checks and focused regression tests
* ephemeral Docker image execution for daily automation
* separate publication-gate and deep-validation paths
* success/failure and achievement notifications
* production MariaDB migration from 10.5 to 11.8

Not yet complete:

* complete migration of production schedules from Mac cron to cron on
  `cycling-prod`
* routine monitoring dashboard
* verified persistent OAuth-token rotation wiring for ephemeral containers
* automated retries beyond current request-level retry behaviour
* expanded raw, silver, and health data quality run outputs
* execution-path simplification across R entry points, native wrappers, cron,
  and Compose

## Immediate Goal

Introduce platform automation, build the first reusable gold analytical
objects, and begin migration into `cycling-analytics`.

The frozen scraper should not drive the target architecture, and its tables
should not be recreated one-for-one unless they represent reusable analytical
concepts.

## Active Milestone: Platform Operational

Outcome: raw and silver ingestion can run unattended and downstream projects do
not need to trigger ingestion manually.

Work:

1. Complete scheduling of the Compose daily job on `cycling-prod`.
2. Confirm raw, silver, required gold, validation, and notification behaviour
   under unattended container execution.
3. Confirm idempotent incremental ETL.
4. Define failure recovery that avoids manual database repair.
5. Add success/failure notifications.
6. Add operational monitoring and data quality reporting.

Exit criteria:

* Raw, silver, and required production gold layers are automated.
* Incremental ETL is reliable.
* Failed runs recover cleanly.
* Notifications report success and failure.
* Downstream projects never interact directly with ingestion.

Gold processing is orchestrated by `run_daily_platform.R` after successful
Silver publication checks. `run_raw_ingestion.R` itself remains Raw-focused.

## Migration Strategy

The agreed scraper replacement approach is:

1. Freeze the legacy scraper.
2. Build `cycling-analytics` alongside it.
3. Initially reproduce dashboard functionality using `cycling-platform`.
4. Retire the scraper and `strava_data` database.
5. Incrementally refactor and modernise the analytical code.

Do not attempt a one-to-one recreation of the scraper architecture.

### Scraper Repointing and Gold Objects

Legacy scraper tables should not be recreated one-for-one. They are frozen
reference examples for the new platform model.

The Coastal project only needs `silver.activities` and
`silver.activity_streams`, and its migration is complete. Broader scraper
replacement moves into `cycling-analytics` and needs product-neutral gold
analytical objects that dashboards, MCP resources, and future coaching features
can share.

Current identified gold objects:

* `gold.activity_best_efforts`: flagship gold object replacing and extending
  the legacy peaks table. Grain is `activity_id` x `metric_name` x
  `duration_seconds`. Include peak value plus effort provenance/location:
  start/end sample index, time, distance, and latitude/longitude where
  available.
* `gold.activity_power_metrics`: power-specific successor to reusable parts of
  the legacy power summaries object. Grain is one row per activity. Include
  `moving_time_seconds`, `average_power_watts`,
  `weighted_average_power_watts`, `normalized_power_watts`,
  `variability_index`, and `work_kilojoules` where available.
* `gold.activity_training_load`: FTP-dependent training-load calculations.
  Grain is one row per activity. Include `ftp_watts_used`,
  `intensity_factor`, and `training_stress_score`.
* `gold.ftp_history`: authoritative FTP timeline, maintained separately from
  activities, for historical training-load calculations.

Gold design notes are tracked in `docs/gold_layer_design.md`.

## Operational Lessons Learned

The Strava historical backfill established several durable engineering rules:

* Large historical repairs should not reuse the incremental ETL path.
* Historical silver rebuilds should use staging tables followed by bulk merge
  into indexed production tables.
* Incremental daily processing and historical rebuilds are different workloads
  and should have different execution strategies.
* Platform repair tooling should prioritise throughput and recoverability
  rather than simplicity.

## Phase 1: Platform Foundation

Outcome: Strava raw and silver platform foundations are complete.

Status:

* complete

## Phase 2: Platform Automation

Outcome: `cycling-platform` is operational without manual ingestion triggers.

Priority work:

* keep off-host Mac backups scheduled and restore-tested
* complete Compose-job scheduling on `cycling-prod`
* remove duplicate Mac production schedules after cutover
* define retry/recovery behaviour for failed runs
* implement operational monitoring views or dashboard
* continue refining notification content and thresholds as operational evidence
  accumulates
* add data quality result storage and reporting

Automation should be completed before significant MCP development resumes.

## Phase 3: Gold Analytical Layer

Outcome: reusable analytical assets exist on top of conformed silver data.

Priority order:

* build `gold.activity_best_efforts`
* build `gold.activity_power_metrics`
* build `gold.activity_training_load`
* add and curate `gold.ftp_history`
* add further gold summaries only after the first objects are stable

## Phase 4: `cycling-analytics` Migration

Outcome: dashboards, reports, exploratory analysis, and reusable analytics move
out of the frozen scraper project and into `cycling-analytics`.

Priority work:

* consume silver and gold platform objects
* migrate reusable analytical code from the old scraper where it still has value
* avoid compatibility tables that only preserve old implementation details
* retire scraper dependencies once replacement analytics are stable

## Phase 5: MCP Development

Outcome: an MCP server exposes stable platform data to local LLM workflows.

This phase starts only after the platform is stable and automated.

Candidate work:

* design MCP resources around silver/gold entities and `cycling-analytics`
  outputs
* expose read-only tools for athlete, activity, stream, health, and training
  summaries
* document MCP lessons as a learning artefact

## Phase 6: AI Coaching

Outcome: coaching workflows use the MCP server and platform analytics rather
than raw operational tables.

Candidate work:

* weekly review assistant
* ride planning context
* fatigue and recovery summaries
* goal progress reporting

## Deferred Raw Endpoints

These remain useful but are lower priority than platform stabilisation, gold
objects, and `cycling-analytics` migration:

* Strava athlete
* Strava zones
* Strava routes

## Technical Debt

Near term:

* owner reports continuous canonical activity identity deployed with 3,964
  published activities and mappings, a genuine `SOURCE_ALLOCATION`, five healthy
  diagnostics and resolved connection-cleanup warnings; overnight deep validation
  remains pending and is not independently verified here
* retain exact MariaDB 11.8 and named-account backup/restore trigger-preservation
  checks as explicit canonical identity evidence gates
* build an owner-approved reusable, isolated Mac integration environment with
  Docker Compose MariaDB 11.8.8, named migration/runtime/backup/restore accounts,
  production-equivalent privileges, repeatable integration execution and
  trigger-inclusive logical recovery tests, isolated from production credentials
  and data
* G3A geographic calculation foundation and acceptance remediation were formally
  accepted on 17 November 2026; G3B.1 GPS research reconciliation was accepted
  and closed on 18 November 2026 without creating production qualification policy
* G3B.2 technical extraction and G3B.2A scientific reconciliation were accepted
  and closed on 20 November 2026; the accepted supplementary office-onset evidence
  and final owner decisions are preserved in the v2 reconciliation package, with
  all original requests accounted for and no governed label or production rule
  created; G3B.2B diagnostic synthesis is the next milestone but is not commenced
* establish source-correction invalidation before permitting activity cropping:
  a future crop must regenerate activity geographic evidence and propagate removal
  or chronology changes through lifetime tile visitation and attribution
* isolate pinned Explorer fixture conformance from the mutable sibling checkout:
  the G3A tests require Explorer revision `f93beddc07a0d2b6378a596cc1b2a9ac7f4b55ca`,
  while a later local Explorer checkout currently causes two otherwise unrelated
  Platform test failures; retain fixture hashes and revision pinning rather than
  weakening conformance checks
* future governed geographic persistence must still establish representation
  identity, full-resolution eligibility, sample lineage, chronology and
  qualification versioning
* add a bounded deadlock/serialization retry policy around transactional
  publication only if operational evidence shows MariaDB concurrency failures;
  do not weaken source-map uniqueness or immutability guarantees
* decide whether standalone Silver-only publication needs its own terminal
  completeness validation contract in addition to the existing governed
  pipeline publication validation
* consider set-based canonical identity resolution if measured publication
  overhead becomes material; the initial implementation deliberately favours
  simple per-activity correctness and exact `BIGINT` handling
* measure gear observation coverage and retain unresolved historical gear IDs
  as visible source debt; canonical equipment identity is a separate future
  domain and must not reuse activity identity
* investigate the 2026-11-16 Google Health repeated OAuth-refresh/internal
  failure (the 2026-11-17 scheduled run recovered without intervention; root
  cause remains unknown)
* complete production acceptance of operational observability Slice 4A and
  retain Slice 4B notification delivery as deferred work
* repair the pre-existing legacy test bootstrap/isolation failures without
  obscuring new regressions
* separately repair the mutable Explorer checkout pin tests; the current
  working Explorer revision causes two known geographic-foundation fixture
  failures and must not be confused with Platform calculation regressions
* G3B.2B scientific diagnostic methodology was owner-accepted and closed on
  20 November 2026; G3B.3A measurement consolidation was owner-accepted and
  closed on 20 November 2026; G3B.3B independent diagnostics were owner-accepted
  and closed on 22 November 2026; G3B.3C.1 was owner-accepted and closed on
  26 November 2026, as was G3B.3C.2. C.3–C.5 are superseded, not empirically
  completed; their objectives transfer into G3B.3D. D1 comparable evidence
  was owner-accepted and closed on 26 November 2026, as was D2. D3 closed on
  27 November 2026. E is superseded, not empirically completed; F's conceptual
  design was accepted and closed on 27 November. Standalone G is superseded,
  not empirically completed. Diagnostic objectives transfer into later
  independent qualification-policy evaluation. See the
  [consolidated plan](gps_qualification_g3b3_research_plan.md) for deferrals
  and reopening criteria. Evidence
  partitioning must preserve independent
  diagnostic and later qualification-policy evaluation before holdout exposure
* after implementation, plan prospective geographic validation on deliberate
  exploration rides: reconcile planned and executed movement with recorded
  positions and qualified tiles. Prioritise consequential discrepancies,
  especially false-positive tile qualification, and periodically sample
  apparently successful outcomes. Apply the
  [proportionality principle](gps_qualification_scientific_methodology.md#proportionality-and-prospective-validation)
  at remaining research gates; no prospective work is authorised here
* the first canonical lifetime visited tiles product must support risk-led
  manual review with traceability to qualifying samples and activities.
  Consider marginal boundary support and unexpected support relative to
  penetration, cadence and trajectory, not single-activity support alone.
  Defer ranking design until the actual population exists; prioritisation
  must not override visitation. Correct through governed qualification and
  regeneration. See the [F synthesis](reviews/gps-diagnostic-synthesis-g3b3f-001.md)
  for retrospective review, prospective rides and routine assurance
* GPS research repository rationalisation (R2) was owner-accepted and closed
  on 27 November 2026; see the [archive index](reviews/gps-research-tooling-archive-index-001.md).
  This completes the GPS diagnostic research phase and its housekeeping.
  Operational qualification-policy design is next proposed, not authorised.
  Standalone G remains superseded. Before production qualification implementation,
  retain the archive and its reproduction prerequisites.
  Inventory research-specific scripts, tests, prototypes, generated artefacts
  and documentation; map dependencies and reproduction requirements; separate
  reusable Platform capabilities from one-time research tooling. Preserve
  findings, methodological decisions, limitations, counterexamples, evidence
  traceability, immutable external packages and the archived tooling needed
  to reproduce them. Propose justified removal of obsolete extraction scripts,
  temporary builders and superseded prototypes from the active repository.
  The accepted R1 disposition and archival gates bounded R2; further removal
  still requires owner approval.
* establish a demonstrably independent whole-activity evaluation reserve
  before substantive reference review. Predeclare enrolment, partition,
  exposure/access controls and reference requirements; include ordinary
  movements and recording behaviour. Freeze the policy, structural
  comparator, diagnostic questions and reference-review protocol before
  exposure. See the [programme closure](reviews/gps-diagnostic-research-programme-closure-001.md)
  for the transferred diagnostic scope. No acquisition or partition change
  is authorised; further legacy exposure forensics are deferred.
* make reliable detection of positional source amendments (including Strava
  crops), assessment invalidation, reassessment, activity contribution
  reconciliation and regeneration of affected canonical geographic products
  downstream implementation and acceptance requirements.
  Verify additions, removal of a tile when its last qualifying observation
  disappears or ceases to qualify, and retention where qualifying support
  remains. Preserve historical evidence against the examined revision; do
  not assume current refresh paths satisfy these requirements. See the
  [F synthesis](reviews/gps-diagnostic-synthesis-g3b3f-001.md#source-revisions-and-geographic-reconciliation).
* in later qualification-policy evaluation, measure how often unscoped
  material concerns prevent activity-wide default acceptance and assess whether
  the resulting exclusion of otherwise credible observations is proportionate.
  Evaluate against the no-diagnostic structural comparator; F sets no
  operational rule for resolving these concerns.
* require G3B.3C cumulative-discrepancy research to retain representation
  provenance: Kingston activity `15562928333` demonstrates that Strava can
  supply coordinates and redistribute distance across missing FIT position
  evidence, materially reshaping an excursion and its arithmetic cancellation;
  the exact upstream algorithm and prevalence across activities remain unknown
* retain the accepted 24 November 2026 cross-activity FIT provenance cases as
  G3B.3C examples and counterexamples: Cannon Street preserves FIT-native
  displacement with ordinary measurements, the underground car-park discrepancy
  persists through geographic recovery, and the ordinary-control discrepancy is
  FIT-native; the agreed research question concerns temporal structure rather
  than treating cumulative discrepancy as GPS error
* consider a future read-only logical integration of the original FIT archive at
  `~/Documents/Cycling/Rides Archive/<Ride Year>/`: inventory files and hashes,
  retain recording/device metadata, map recordings to canonical activity
  identities with explicit confidence and lineage, and support bounded research
  access; this is nonblocking for G3B.3C and does not authorise production FIT
  ingestion, schema changes, archive relocation or a physical migration
* characterise the operational Strava speed representation before using
  speed-derived evidence in GPS qualification policy: inventory historical
  stream availability, establish Raw/Silver lineage and FIT preservation or
  transformation, compare with Strava reported-distance increments, investigate
  smoothing/redistribution/temporal alignment and Kingston's downstream-supplied
  movement interval, and distinguish FIT-originated from other sources where
  evidence permits; this is research-only, must separate observation from
  inferred mechanism, and is not a prerequisite for G3B.3C

* expand automated tests where they reduce regression risk
* add raw data quality checks comparing promoted columns to source payloads
* track payload serialization version for raw entities where relevant
* decide migration strategy for existing populated databases
* remove or archive obsolete raw tables once replacements are validated
* audit and simplify execution/orchestration layers without changing
  operational guarantees
* bring production Compose/infrastructure configuration under an explicit
  version-controlled ownership model

Later:

* convert project to an R package
* replace broad `source()` loading with package-style loading
* externalise schema names
* standardise SQL construction patterns
* detect new fields returned by source APIs
