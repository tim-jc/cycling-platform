# GPS research tooling archive index

27 November 2026 · R2 owner-accepted and closed · Source baseline
`59be964dc901843dbb04512515e5443aa0463faa`

The separate archive is
`~/Documents/Cycling/audits/gps-research-tooling-archive-v1-2026-11-27/`.
Its `file_manifest.csv` covers 534 files: 530 exact tracked baseline files
under `source/`, two package-specific builder variants, a reproduction README
and the per-file R1 disposition index. The complete source layout preserves
transitive dependencies, historical settings, tests, scripts, dependency
lockfile and historical documentation without embedding private evidence or
credentials. External evidence packages remain separate and unchanged.
The disposition index preserves the R1 proposal, not the final removal list.
R2 retained 21 of the 62 scoped files and removed 41 from the active tree.
Two extra files were retained unchanged to preserve active regression
coverage: the measurement test sources
`R/quality/verify_gps_measurement_reproduction.R`, and the existing duplicate
timestamp test (outside the original inventory) checks
`scripts/audits/extract_gps_duplicate_timestamps.R` directly. Both are also
archived.

## Active workflows

The measurement foundation, independent diagnostic module and their tests
are retained intact. Diagnostic interpretation branches and settings are
research-only, not qualification policy. Single-activity audit, calibration
manifest generation, bounded and population track profiling and governed
Raw/Silver reference extraction remain active. Their evidence fetch and shared
duplicate-timestamp module are retained. The G3A geometry, tile evidence and
Explorer conformance tests are unchanged. Bootstrap still recursively sources
the active R tree; historical modules now load only from an archive copy.

## Historical commands and prerequisites

Run historical commands from the root of a disposable copy of `source/`.
All paths below are relative to that root. Use the linked record for exact
commands, inputs and dated package revisions. Working copies, not the
archive or immutable evidence packages, are the place to adapt local paths.

| Historical group | Archived entry points and reference |
|---|---|
| Legacy reference windows and targeted extraction | `scripts/audits/generate_gps_track_reference_window_requests.R`, `run_gps_track_reference_windows.R`, `extract_gps_extreme_segments.R`. The duplicate timestamp CLI also remains active for its regression dependency. See [calibration history](../gps_track_integrity_calibration.md). Historical re-extraction requires separately authorised compatible read-only data; source crops can prevent exact recreation. |
| Stage 1 prototype and Stages 2B/2C | `scripts/audits/run_gps_qualification_prototype.R`, `extract_gps_qualification_batch1.R`, `extract_gps_qualification_stage2c.R`, `build_gps_stage2ca_scientific_reconciliation.R`. See [calibration history](../gps_track_integrity_calibration.md) and [Stage 2CA reconciliation](gps-qualification-scientific-reconciliation-g3b2a-001.md). Stage 1's evaluated input inventory is unavailable; do not recover it from quarantined evidence. |
| A reproduction and B evaluation | `R/quality/verify_gps_measurement_reproduction.R` (also retained for the active measurement regression) and `scripts/audits/run_gps_independent_diagnostic_research.R` (archived only). See [quantitative reproduction](gps-measurement-g3b3a-quantitative-reproduction.md) and [B closure](gps-independent-diagnostics-g3b3b-001.md). Use associated immutable calibration inputs, not an independent partition. |
| FIT provenance and three-way measurements | `scripts/audits/reconnoitre_fit_archive_candidates.py`, `decode_fit_*measurement*.py`, `build_fit_*provenance.R`, `build_fit_three_way_measurement.R`. See [Kingston](gps-fit-provenance-kingston-001.md), [cross-activity](gps-fit-provenance-cross-activity-001.md) and [three-way](gps-fit-three-way-measurement-001.md). Preserve original source hashes and pinned decoder requirements. For exact package builder variants, use the matching `variants/<package>/scripts/audits/` overlay on the disposable tree. |
| C.1/C.2 and D1–D3 | `scripts/audits/build_fit_cumulative_disagreement.py`, `build_local_fit_disagreement.py`, `build_gps_comparable_evidence.py`, `build_gps_diagnostic_interactions.py`, `build_gps_incremental_utility.py`. See [C.1](gps-cumulative-disagreement-g3b3c1-001.md), [C.2](gps-local-cumulative-disagreement-g3b3c2-001.md), [D1](gps-comparable-diagnostic-evidence-g3b3d1-001.md), [D2](gps-diagnostic-interactions-g3b3d2-001.md) and [D3](gps-incremental-positional-utility-g3b3d3-001.md). Their existing package manifests carry input references and hashes. Keep the relative R/Python source layout and upstream packages. |

See the archive README for renv, Python, graphics, Explorer, local path and
bootstrap prerequisites. No complete replay of empirical research is claimed.
The complete source export closes the code/layout gap in the older package
roots, but does not recreate unavailable historical inputs or lock the
unrecorded historical system environment.

R2 does not change the six methodological principles, the canonical tile rule,
source mutability and invalidation requirements, or the independent policy
evaluation obligations recorded in [programme closure](gps-diagnostic-research-programme-closure-001.md).

All 534 archive manifest entries verified. Archived bootstrap and six
representative synthetic test files passed. Reduced active bootstrap, offline
platform smoke checks, six CLI usage guards and retained caller checks passed.
Across nine active test files, 411 assertions passed. Four baseline errors
reproduced before and after: two Explorer checkout-pin errors and two legacy
test-isolation errors for `legacy_running_execution_targets()`. The temporary
missing-helper regression was resolved by restoring the required dependencies.
No remaining rationalisation regression was identified in the checks performed;
this is not a full-suite pass. No production connection or historical
empirical run was used. No dependency lockfile or retained code changed.
