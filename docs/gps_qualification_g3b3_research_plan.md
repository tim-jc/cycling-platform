# G3B.3 candidate diagnostic research plan

Status: owner-approved consolidation; A, B, C.1 and C.2 accepted and closed;
D1–D3 and F owner-accepted and closed; E superseded;
standalone G superseded; diagnostic research and R2 housekeeping closed

## Research governance

G3B.3 retains seven lettered research stages, with C split into subincrements. Approval
of this plan does not authorise any increment. Each increment requires a bounded
commission, declared evidence inputs, explicit deliverables and acceptance
criteria, an owner review gate, and a separate closure decision before the next
increment starts.

The work develops measurements and diagnostics before any qualification policy.
It uses synthetic fixtures and calibration evidence, preserves the existing
holdout, records parameters without selecting production thresholds, and creates
no automatic qualification or production integration.

Every diagnostic evaluation uses a common framework:

1. successful detection of supported target phenomena;
2. missed detection in reviewed target cases;
3. legitimate behaviour incorrectly flagged;
4. sensitivity to candidate parameters and descriptive scales; and
5. missing, malformed, degenerate or unavailable evidence.

Outcomes must be reported per case and cannot be collapsed into one quality
score. Detection performance and boundary performance are evaluated separately.

## G3B.3A — Measurement consolidation

**Milestone status.** Owner-accepted and closed on 20 November 2026.

**Objective.** Inventory and assess existing Platform measurement capabilities
before adding code. Consolidate, reuse and verify existing time, coordinate,
distance, speed, bearing, repetition, bridge and contextual measurements. Add a
new implementation only for a demonstrated semantic or coverage gap.

**Deliverables.** Capability inventory with source locations and semantics;
duplication/gap analysis; canonical research measurement vocabulary; synthetic
edge fixtures; reproduction of all 54 accepted quantitative findings; bounded
recommendations for any missing measurements.

**Acceptance criteria.** Every candidate measurement is classified as reusable,
reusable with correction, missing or unsuitable; numeric/missing/degenerate
semantics are explicit; existing calculations are verified rather than silently
replaced; no diagnostic or classification output is introduced.

**Owner gate.** Owner accepts the inventory, consolidation decisions and any
proposed additions before G3B.3B.

## G3B.3B — Independent diagnostics

**Milestone status.** Owner-accepted and closed on 22 November 2026.

**Objective.** Develop temporal, repetition, implied-movement, bearing and
distance-consistency diagnostics independently using the common evaluation
framework.

**Deliverables.** Independently callable diagnostic algorithms; versioned
evidence outputs; per-candidate evaluation reports covering detections, misses,
legitimate flags, sensitivity and missing evidence; counterexample register.

**Acceptance criteria.** Each diagnostic is explainable and independently
testable; evaluation includes ordinary, stationary and disturbed controls;
failures and contradictory signals remain visible; no combined rule, threshold
policy or automatic qualification is created.

**Owner gate.** Owner reviews empirical behaviour and separately accepts each
candidate retained for subsequent research.

## G3B.3C — Cumulative discrepancy research

**Agreed objective.** Investigate whether the temporal structure of cumulative
disagreement provides useful additional diagnostic evidence about the nature
and extent of a disturbance. Cumulative discrepancy is not a direct measure of
GPS error.

The separately commissioned methodology should evaluate magnitude, persistence,
excursion shape, cancellation and boundary behaviour. Rolling-window,
event-driven excursion and near-zero-reset representations remain independent
research candidates rather than approved algorithms or defaults.

**Provenance prerequisite.** The Kingston FIT investigation demonstrated that
upstream representation processing can create or materially reshape cumulative
geographic-versus-reported discrepancy. G3B.3C must preserve representation
lineage, distinguish missing original FIT coordinates from Strava-supplied
coordinates, and must not interpret arithmetic cancellation as positional
recovery. FIT-native and Strava-derived trajectories are separate research
representations where both exist. This is a design constraint, not authority to
commence G3B.3C.

The empirical comparison set must preserve four contrasting patterns: Kingston
downstream representation processing; Cannon Street FIT-native positional
displacement with ordinary measurements; the FIT-native underground car-park
interruption and persistent discrepancy; and the FIT-native isolated discrepancy
during credible ordinary movement. These cases are examples and counterexamples,
not a population sample.

Speed-derived context may be considered where its representation provenance,
integration convention and common interval eligibility are explicit. It is not
required for cumulative-discrepancy research and must not bridge unavailable
evidence. Accumulated discrepancy level, active accumulation, arithmetic
cancellation, positional disturbance and geographic recovery remain distinct.

**G3B.3C.1 — Complete.** Owner-accepted and closed on 26 November 2026.
Whole-recording characterisation and subsequent clarifications are recorded
in the [C.1 closure record](reviews/gps-cumulative-disagreement-g3b3c1-001.md).
Arithmetic cancellation stays a descriptive supporting statistic, not
independent evidence or an established diagnostic candidate.

**G3B.3C.2 — Complete.** Owner-accepted and closed on 26 November 2026.
See the [C.2 closure and errata](reviews/gps-local-cumulative-disagreement-g3b3c2-001.md)
for local-support comparisons, conditional sign-order results and limitations.
Descriptive utility was demonstrated; additional evidence of positional
inaccuracy or improved delimitation was not established.

**Owner-approved consolidation — 26 November 2026.** C.3 contextual comparison,
C.4 geographic assessment and C.5 incremental diagnostic utility are superseded
through consolidation into D, not completed empirically. C.1 and C.2 remain
accepted and closed. D1–D3 were separately commissioned and accepted. E is
superseded, not empirically completed; F's conceptual design is accepted and
closed. Standalone G was superseded without empirical completion.

| Superseded increment | Outstanding scientific objective | Revised destination |
|---|---|---|
| C.3 — Contextual comparison | Compare local signed/absolute change, active accumulation versus persistent level, concentration, excursion shape, cancellation and boundary behaviour across scales and movement contexts; preserve support, sparse endpoints, cadence and missingness. | D1 defines comparable support; D2 evaluates context and scale sensitivity using C.1/C.2 rather than duplicating their characterisation. |
| C.4 — Geographic assessment | Compare numerical starts, ends and excursions with independently reviewed positional disturbance, credible controls and legitimate interruptions; document misses, false flags, contradictory cases and unavailable evidence. | D2 aligns existing geographic and numerical evidence; D3 assesses presence and delimitation separately, preserving provenance in owner-review material. |
| C.5 — Incremental diagnostic utility | Test whether temporal structure adds useful information beyond segment magnitudes, concentration and unordered summaries, and beyond other diagnostic families; distinguish descriptive gains from positional utility. | D3 compares individual-family observations with combined evidence on the same cases and support, documenting gains, misses, legitimate flags, sensitivity and uncertainty. |

The prior plan stated the C objectives and prototype requirements jointly; this
mapping uses the owner-assigned C.3–C.5 titles, not a claim that individual
commissions existed. No scientific objective is lost. The former deliverable of
three standalone implementations is not transferred as a requirement: new
rolling calculations are justified only by a specific contextual support gap;
standalone event-driven and near-zero-reset prototypes are deferred. Formal
episode lifecycle semantics remain E, not D.

## G3B.3D — Multi-scale contextual and combined diagnostic analysis

**Objective.** Investigate whether complementary diagnostic measurements across
local scales and movement contexts add evidence about the presence, nature and
extent of positional disturbances. Study how existing evidence interacts rather
than adding measurement families.

- **Complementarity:** What changes the interpretation beyond the individual
  measurements? Identify mathematical relationships and shared inputs before
  treating signals as additional information.
- **Corroboration:** When unusual signals coincide, test whether the combination
  adds distinct evidence or repeats a common position, timestamp or distance
  dependency.
- **Contradiction:** Preserve adverse numerical evidence during credible movement
  and numerically ordinary behaviour during known displacement; neither overrides
  the other automatically.
- **Context:** Compare surrounding behaviour across scales to distinguish
  movement, interruptions, processing effects and positional disturbance where
  evidence permits. Surrounding samples are not presumed geographically credible.

Reuse the accepted measurement foundation and independent spatiotemporal
discontinuity, repetition/stagnation, implied speed and directional measures,
plus local signed/absolute distance disagreement, concentration and temporal
organisation. Cumulative trajectories, cancellation, run lengths, serial
dependence and random-order comparisons remain supporting capabilities only
where justified. Keep FIT and downstream representations separate as appropriate;
record provenance, availability and common support. Observation, timer,
geographic and measurement continuity are distinct. Do not reconstruct or bridge
unavailable support. Neither distance is ground truth; disorder does not imply
positional error, and random order is not a model of accurate GPS recording.
Numerical disagreement and positional disturbance can have different boundaries.

**Initial evidence.** Existing immutable calibration cases only: credible
ordinary movement with large disagreement, Cannon Street’s numerically ordinary
displacement, Kingston downstream reconstruction and cancellation, Reading’s
sparse endpoint pair, car-park timer pauses, reviewed repetition/stationary
controls, and reviewed onset/recovery without compelling numerical signatures.
Do not generalise reviewed windows to complete recordings. Population expansion
requires justification and separate owner approval; preserve the holdout.

### Approved delivery sequence — separate research gates

D1 was owner-accepted and closed on 26 November 2026; see the
[comparable evidence review](reviews/gps-comparable-diagnostic-evidence-g3b3d1-001.md).
D2 used that evidence for an
[exception-led comparison](reviews/gps-diagnostic-interactions-g3b3d2-001.md)
owner-accepted and closed on 26 November 2026. D3 was subsequently commissioned;
its [bounded comparative review](reviews/gps-incremental-positional-utility-g3b3d3-001.md)
found descriptive gains without demonstrated positional detection or
delimitation gains. The owner accepted D3 and superseded E on 27 November
2026. F was separately commissioned as design only. No increment establishes
activity-wide default acceptance or sample-level rules.

| Step | Objective and reuse | Open methods | Deliverable and owner decision | Exclusions and criterion to proceed |
|---|---|---|---|---|
| D1 — Comparable evidence | Align G3B.3A/B outputs, C.1/C.2 support and immutable review references. | Common support, count versus clock alignment, partial windows, irregular cadence, representation and sparse endpoint treatment. | Owner reviews a traceable case/evidence matrix, dependency inventory and support/availability contract. | No new diagnostics or empirical population. Proceed only if enough comparable evidence remains for a meaningful contrast; otherwise document the gap. |
| D2 — Interactions and context | Use D1 to examine complementarity, corroboration, contradiction and context across descriptive scales and movement conditions. | Which contextual comparisons are credible, cadence/movement conditioning, legitimate dependence, exchangeability and sensitivity to gaps/boundaries. | Owner reviews case comparisons and counterexamples, including missing evidence and whether context changes interpretation. | No event rules, stochastic model selection or geographic relabelling. Proceed only for a concrete incremental-utility question that is novel, useful and proportionate. |
| D3 — Incremental positional utility | Compare individual-family and combined interpretations on common support against existing review; distinguish presence, nature and extent. | Qualitative comparison protocol, treatment of disagreement or uncertainty, and separate evidence for detection and delimitation. | Owner reviews gains, misses, legitimate flags, scale sensitivity and unresolved cases; decides whether findings justify E or require deferral. Negative and inconclusive results are valid. | No holdout, prevalence/performance claims, scores or qualification. Proceed to episode research only if meaningful detection or delimitation is feasible. |

Apply novelty, potential GPS qualification utility and proportionality at every
gate. Defer elaborate stochastic models, device-specific distance estimation
mechanisms, standalone cumulative reset rules and event-detection prototypes,
optimised windows and weighted scores. Reopen only when a specific gap is shown
by evidence, the expected benefit justifies the effort, and the owner separately
authorises it. Preserve capabilities and unresolved limitations. No operational
scales, thresholds, weights, event rules, qualification criteria or real-time
design are selected. Retain the preference to avoid false-positive tile
qualification without introducing a policy.

Under the
[proportionality and prospective validation principle](gps_qualification_scientific_methodology.md#proportionality-and-prospective-validation),
judge further effort by its likely effect on geographic qualification, not
the complexity of explaining past anomalies. D3 remains a bounded assessment
of incremental positional utility on existing evidence. If it is negative or
inconclusive, consider closing the line of inquiry rather than expanding it.
Do not make exhaustive retrospective explanation a prerequisite for later
implementation. After implementation, prioritise prospective reconciliation
of deliberate exploration rides and investigate consequential discrepancies,
especially false-positive tile qualification; periodically check apparently
successful outcomes. This plans validation only and does not authorise it.


## G3B.3E — Diagnostic episode modelling

**Status.** Owner-superseded on 27 November 2026 on proportionality grounds,
not empirically completed. D3 did not establish a sufficiently credible
prospect that formal episode modelling would improve geographic qualification.

| Outstanding E objective | Disposition |
|---|---|
| Interpret onset, persistence, recovery, intermittent or overlapping evidence, and episodes unresolved at activity termination. Keep detection distinct from boundary interpretation. | Retain as safeguards in F: unknown boundaries remain unknown; gaps do not imply continuous disturbance; numerical and geographic boundaries can disagree; no fabricated terminal recovery. Retain the concepts without defining formal episodes. |
| Understand where a disturbance or uncertain boundary changes geographic qualification, including missed or falsely qualified tiles. | Suitable for prospective validation after implementation: compare planned and executed route, recorded positions and qualified tiles on deliberate exploration rides. Check consequential discrepancies, particularly false positives, and periodically inspect apparently successful outcomes. This does not establish survey-grade positional truth. |
| Develop an in-memory episode contract and lifecycle for known/unknown starts and ends, gaps, intermittent and overlapping episodes and terminal unresolved states; reconstruct examples and formally evaluate episode boundaries separately from detection. | Defer formal modelling, reconstruction and evaluation. The objectives remain unresolved and the expected benefit does not justify further work on current evidence. |

Reopening formal episode research requires a specific evidence-backed
qualification problem, a proportionate expected benefit and separate owner
authorisation. F does not depend on a completed episode model.

## G3B.3F — Cross-diagnostic synthesis

**Status.** Conceptual design owner-accepted and closed on 27 November 2026.
The [synthesis](reviews/gps-diagnostic-synthesis-g3b3f-001.md) proposes
diagnostic dispositions, minimum activity assessment semantics, a structural
comparator, and continuous geographic validation. It retains E's safeguards
without modelling episodes or authorising implementation.

**Objective.** Describe co-occurrence, sequence, lag, contradiction and
independence among versioned diagnostics without creating a qualification engine.

**Deliverables.** Traceable case matrices; relationship/lag descriptions;
supporting and adverse examples; sensitivity to missing diagnostics; hypotheses
for later qualification-policy research.

**Acceptance criteria.** Source diagnostics remain independently inspectable;
correlation is not presented as causation; contradictory evidence remains visible;
no composite score, automated classification or policy threshold is produced.

**Owner gate.** Owner decides whether evidence is mature enough to design a
separate qualification-policy research programme.

## G3B.3G — Standalone independent diagnostic evaluation (superseded)

**Status.** Owner-superseded on 27 November 2026, not empirically completed.
The [programme closure and exposure audit](reviews/gps-diagnostic-research-programme-closure-001.md)
found no established independent population suitable for G and no documented
independent policy reserve. Independent diagnostic transferability has not
been demonstrated.

**Transferred evaluation.** Later independent qualification-policy evaluation
must compare against acceptance of all structurally valid positions and
separately report measurement behaviour/support, diagnostic transferability,
detection/misses, specificity/misleading adverse interpretations,
delimitation/attribution where references permit, and undefined,
uninformative or unavailable evidence. Freeze the complete candidate policy,
comparator, diagnostic questions and reference review protocol before exposure.
Prioritise pair chronology/displacement, pair implied movement, exact position
and timestamp repetition and the existing joint pair interpretation at frozen
research settings. Exclude bundled contextual and investigative classifiers
unless separately authorised; research settings are not operational thresholds.

**Prerequisite.** Approve a demonstrably independent whole-activity reserve,
enrolment, partitioning, access and exposure controls, and reference
requirements before substantive review. Do not split an activity by window,
revision or representation or re-use exposed evidence as independent
validation of a refinement. Preserve ordinary recording behaviour as well as
disturbance contrasts. Diagnostic transfer, qualification benefit and
geographic outcomes remain separate; negative and inconclusive findings count.

**Repository rationalisation.** R2 was owner-accepted and closed on 27 November
2026; see the [archive index](reviews/gps-research-tooling-archive-index-001.md).
The research phase and its housekeeping are complete. Operational
qualification-policy design is next proposed, not authorised. Independent
reservation, evaluation against the accept-all comparator, source-revision
invalidation and geographic outcome validation remain outstanding.
Standalone G remains superseded, not empirically completed.

## Cross-cutting dependencies

Production use still requires durable stream representation and sample identity,
authoritative chronology, full-resolution eligibility, diagnostic and policy
versioning, reproducible evidence persistence, and source/policy invalidation.
These do not block pure research but prevent production qualification claims.

Each increment should deliver synthetic fixtures, calibration-only evidence,
version identities, counterexamples, parameter records and an owner review. No
production integration or subsequent increment is implicit.
