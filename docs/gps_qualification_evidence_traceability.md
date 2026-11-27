# GPS qualification evidence traceability

Status: G3B.2B owner-accepted and closed, 20 November 2026

This matrix traces the methodology to accepted calibration evidence. “Decision”
means an owner-approved methodological choice, not an experimentally proved fact.

| Principle | Classification | Evidence | Quantitative/contextual support | Counterexample or limitation |
|---|---|---|---|---|
| Plausible local movement does not prove absolute position | Empirical finding | `31690375` samples 87–108 | Displaced north of road while direction and distance agreement remain plausible | Absolute position was established through owner geographic review, not an independent reference |
| An anomaly does not equal positional error | Empirical finding | `989877988` 211→212 | 15.3997 m geographic distance, zero reported increment; endpoints and segment accepted | Reported distance is not independent truth |
| Positional error can coexist with extreme anomaly | Empirical finding | `31856627` 5392→5393 | 134.528 m in 3 s inside a longer displaced episode | Extreme movement helps detect an anomaly but does not identify episode boundaries |
| Numeric onset/recovery may be unremarkable | Empirical finding | `31856627` 5357→5358 and recovery at 5415 | Onset: 9.565 m/3 s, 9.6 m reported, −0.035 m discrepancy, 11.462° segment bearing change | Owner's route-turn estimates are contextual, not the same measurement |
| Active accumulation differs from persistence | Empirical finding/research direction | `15562928333` Strava Raw/Silver 1459–1472; `44605096` 785→786 | Strava representation: −44.457 m excursion then +45.942 m reconciliation versus isolated +8.122 m step with persistence; original FIT does not contain the Kingston excursion in the same form | Some credible traces accumulate gradually; some disturbances never reconcile; upstream representation processing can reshape the measured pattern |
| Observation provenance and positional credibility are independent | Empirical finding/research constraint | FIT/Strava studies for `15562928333`, `31690375`, `1128729284` and `44605096` | Kingston has downstream-supplied positions; Cannon Street preserves inaccurate FIT positions; the car-park disturbance and ordinary-control discrepancy are FIT-native | Four selected cases establish possibilities, not prevalence, device effects or an automatic provenance classification |
| Arithmetic cancellation is not geographic recovery | Empirical finding/research constraint | Kingston versus `1128729284` samples 358–370 | Kingston cancellation is materially shaped downstream; car-park discrepancy remains about +98 m through geographic recovery | Strava-only evidence generally cannot establish original recording provenance |
| Three movement representations are not three independent sources | Empirical finding/research constraint | Full original FIT recordings for `15562928333`, `31690375`, `1128729284` and `44605096` | Recorded speed is associated with but not an exact tested derivative of reported distance; pairwise signed differences are algebraically dependent | Shared estimators, filtering, sensor fusion and temporal alignment remain unknown |
| Recorded speed cannot reconstruct unavailable movement | Empirical finding | Kingston FIT 1460–1470; car-park 359→360 and 363→364 | Kingston position and speed are simultaneously missing; prolonged/timer-interrupted intervals are ineligible for endpoint integration | Endpoint speeds do not observe movement within a gap |
| Three-way consistency does not establish credibility | Empirical finding | Cannon Street FIT 87→110 | Geographic, reported and integrated-speed totals remain relatively close through known positional displacement | Absolute geographic credibility comes from separate contextual evidence |
| Numeric recovery may precede geographic recovery | Empirical finding | `3057187825` initial acquisition; `1128729284` 358–370 | Local distance agreement improves before samples 40 and 370 geographic recovery | No unique numerical recovery signature was established |
| Duplicate observations are not inherently bad positions | Empirical finding | `31722499` samples 1–20; `31709557` samples 1–138 | Identical position/time records can be geographically correct | Repetition does not establish stationary duration or source mechanism |
| Endpoints and segments require separate qualification | Decision supported by evidence | `31856627` 6239→6240; `15562928333` 10420→10421 | Accepted endpoints with rejected connecting geometry | Unobserved route cannot be reconstructed from endpoint agreement |
| Physical plausibility is not established credibility | Empirical finding | `158147957` samples 1009–1013 | Plausible former-office context, final outcome `UNCERTAIN` | Manual familiarity can both correct and bias review |
| Uncertainty is a first-class outcome | Owner methodological decision | `158147957` final reconciliation; `3057187825` 16→17 | Evidence is plausible yet insufficient or contradictory | Detailed operational burden of evidence remains undecided |
| Conservative sample-only visitation | Owner methodological decision | Accepted G3A contract and reviewed stationary examples | Only accepted full-resolution observations qualify tiles | Can produce intentional false negatives relative to segment-inference systems |
| External comparison is validation, not truth | Owner methodological decision | VeloViewer compatibility target | Disputed tiles can target evidence review | Comparator may differ in source completeness, geometry or evidence policy |
| Positive evidence also requires audit | Owner methodological decision/future method | No independent production audit performed | Prevents a missing-tile-only programme becoming progressively permissive | Prospective methodology still requires implementation and evaluation |
| Source or policy changes require regeneration | Architectural consequence | `158147957` cropping consideration; G3A replacement semantics | Activity and lifetime tile evidence may be removed or reattributed | Production lineage and invalidation mechanisms remain unresolved |

Primary sources are the v2 decision ledger, contextual findings, boundary
register and quantitative verification in
`~/Documents/Cycling/audits/gps-qualification-stage2ca-scientific-reconciliation-v2-2026-11-20`.
The holdout partition was not inspected.

## Whole-recording cumulative disagreement

C.1 contrasts whole-recording original FIT results with focused geographic
review: Reading FIT 10420→10421 dominates Kingston's total; all 70 added
car-park endpoint pairs overlap timer pauses and contribute positively.
Cannon Street and the ordinary control disagree in opposite directions with
any simple numerical-to-geographic interpretation. See the
[G3B.3C.1 closure record](reviews/gps-cumulative-disagreement-g3b3c1-001.md).

## Local cumulative disagreement and temporal structure

The ordinary control exhibits the largest aggregate transition deficit
(−11.09 pp), although only its reviewed focus is geographically assessed.
The Kingston primary FIT tally is 1,700 exact zeros, not 1,698 as stated in
the immutable narrative; switch results are unchanged. See the
[G3B.3C.2 closure record](reviews/gps-local-cumulative-disagreement-g3b3c2-001.md).

The consolidated D plan carries C.3 contextual, C.4 geographic and C.5
incremental-utility objectives forward. Link each comparison to original
reviewed windows, measurement support and dependencies. Do not generalise
local geographic review to a whole recording or expose the holdout. See the
[consolidated research plan](gps_qualification_g3b3_research_plan.md).

D1 links native diagnostic support and existing geographic reviews without
attributing responsibility. Exact pair matches require representation and
measured-value checks; a nested window is context, not independent
corroboration. Numeric overlap in FIT and Silver indices is not an identity
match. See the [D1 evidence matrix and limitations](reviews/gps-comparable-diagnostic-evidence-g3b3d1-001.md).

D2 preserves original evidence IDs, native support and review associations.
Ordinary settings, adverse numerics and geographic assessments remain
distinct. See the [D2 case findings](reviews/gps-diagnostic-interactions-g3b3d2-001.md)
for both useful contrasts and undetected geographic boundaries.

D3 compared individual and pair-only interpretations against explicitly
nested context on the same reviewed contrasts. After removing repeated
shared-input interpretations, descriptive gains remained; new positional
detection and delimitation were not established. See the
[D3 comparison and provenance limits](reviews/gps-incremental-positional-utility-g3b3d3-001.md).

The owner superseded E on proportionality grounds. Unknown onset, persistence,
recovery and continuity remain interpretive safeguards for F, not resolved
boundary findings. The [research plan](gps_qualification_g3b3_research_plan.md#g3b3e--diagnostic-episode-modelling)
tracks prospective tile-outcome questions separately from deferred episode
modelling, reconstruction and evaluation.

F records conditional presumption as a methodological choice, not an
accuracy finding. The [synthesis](reviews/gps-diagnostic-synthesis-g3b3f-001.md)
traces the proposed diagnostic dispositions to accepted evidence, separates
assessment completeness from individual findings, and reserves policy utility
against the structural comparator for later evaluation.

The [programme closure and metadata-only audit](reviews/gps-diagnostic-research-programme-closure-001.md)
records standalone G as superseded, not completed. Independent transferability
remains unproven. Carry the diagnostic questions into later independent policy
evaluation, with separate reporting and a demonstrably independent activity
reserve. Legacy exposure uncertainty is not evidence of independence.
