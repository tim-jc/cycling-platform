# G3B.3F — Diagnostic synthesis

27 November 2026 · Owner-accepted and closed (conceptual design only) · Baseline
`6157b23f3b8ae1e8051254e985f737405de184f9`

## Evidence and design boundary

This synthesis proposes a proportionate assessment design, not an operational
policy. No empirical cases were reopened. The accepted evidence chain is:

- [A measurement foundation](gps-measurement-consolidation-g3b3a-001.md) and
  [B independent diagnostics](gps-independent-diagnostics-g3b3b-001.md):
  retain measurement semantics, missingness and native support; numerical
  anomaly and positional inaccuracy are distinct.
- [C.1 whole-recording](gps-cumulative-disagreement-g3b3c1-001.md) and
  [C.2 local disagreement](gps-local-cumulative-disagreement-g3b3c2-001.md):
  accumulation, persistence and concentration differ. Order adds descriptive
  context; numerical cancellation is not geographic recovery.
- [D1 support](gps-comparable-diagnostic-evidence-g3b3d1-001.md),
  [D2 interactions](gps-diagnostic-interactions-g3b3d2-001.md) and
  [D3 utility](gps-incremental-positional-utility-g3b3d3-001.md):
  support must be verified, shared measurements are not independent
  corroboration, and contextual interpretation improved without demonstrated
  positional detection or delimitation gains. D3 used known calibration
  cases, not independent evaluation.
- [Kingston FIT provenance](gps-fit-provenance-kingston-001.md),
  [cross-activity FIT provenance](gps-fit-provenance-cross-activity-001.md)
  and [three-way movement](gps-fit-three-way-measurement-001.md):
  original and downstream representations can disagree; neither reported
  distance nor recorded speed is established as independent positional truth.
  Do not substitute or join representations by sample ordinal alone.

Conditional presumption of credibility is an owner-approved methodological
principle, not an empirical accuracy finding. The routine set and conceptual
decision semantics below are accepted; operational policy is not. Prevalence, actionable
evidence criteria, qualification benefit and consequential tile-error rates
remain unresolved.

## Candidate diagnostic dispositions

Core means routine **assessment evidence**, not an automatic flag, mandatory
value for every pair, or a reason to withhold acceptance on its own.
Contextual calculations are reviewed only when relevant; investigative
capabilities remain available without routine calculation.

| Measurement | Disposition and native support | Legitimate use, limits and proportionate action |
|---|---|---|
| Spatiotemporal discontinuity: elapsed time, displacement, duplicate/decreasing time and gaps | **Core.** Original consecutive pair and its chronology; report invalid or missing operands. | Establish observed endpoint separation and discontinuity, not the path. Stops, sparse recording and Reading's credible endpoints show why gaps alone cannot withhold endpoint acceptance. Mark continuity limits and review consequential exceptions. |
| Implied movement and changes | **Core** for pair speed where positive elapsed time and valid positions exist; **Contextual** for change over an adjacent-pair triplet. | An extreme can question connecting movement, not select the inaccurate endpoint. Speed repeats displacement/time evidence; stops, jitter, legitimate high speeds and ordinary displaced movement limit inference. Inspect endpoints and native context before considering a positional exception. |
| Exact position/time repetition and reported-distance stagnation | **Core** for detecting exact repetition and zero-time support; **Contextual** for run duration, stagnation and following movement. Run plus following pair where available; stagnation uses reported-distance endpoints. | Distinguish duplicate recording from evidence of a measured stationary period. Credible repeated coordinates and genuine stops remain possible. Neither stagnation nor apparent stasis identifies a receiver mechanism or justifies withholding by itself. |
| Bearing, reversal, paired changes and directional return | **Contextual.** Nonzero pair geometry for bearing, shared-endpoint triplet for change, three pairs/four observations for the accepted paired diagnostic. | Clarify route-like versus jump-like movement; hairpins and real turns can resemble an excursion, and coherent Cannon Street movement was displaced. Use to examine competing explanations, not to assign boundaries or an endpoint exception. |
| Geographic/reported distance consistency: signed, absolute and relative disagreement | **Contextual.** Same pair, valid endpoints and matching reported increments; preserve resets and undefined ratios. | Describe measurement disagreement, not which source is right. Shared processing undermines corroboration. The credible ordinary control has a substantial isolated step; examine timing/provenance before considering withholding. |
| Local signed/absolute accumulation and largest-pair share | **Contextual.** Explicit comparable contiguous windows; whole-recording totals only as aggregate context. | Distinguish a step from sustained accumulation, not numerical from geographic onset. Sparse Reading support can dominate; car-park pause accounting changes interpretation. Keep endpoint-only evidence separate; review rather than relabel. |
| Trajectory, excursions, cancellation, sign transitions/runs, serial dependence and random-order comparisons | **Investigative.** Ordered sequence/window with declared continuity, zero handling and adjacency. | Explain structure hidden by unordered totals. Kingston downstream cancellation is representation-dependent; credible controls can depart strongly from random order. No routine positional value demonstrated; retain for specific questions, not a withholding criterion. |
| Movement uniformity, neighbour/bridge coherence and multi-scale comparisons | **Contextual** for existing outputs where support is clear; **Investigative** for additional scale comparisons. Observation/pair with neighbours or window with declared count/time support. | May distinguish isolated from sustained behaviour; straight roads and displaced but coherent tracks can look alike. Missing neighbours and sparse endpoints are not repaired; no inferred bridge qualifies a tile. |
| Recorded speed and three-way FIT comparisons | **Investigative.** Original endpoint speeds, elapsed interval, timer continuity and matching position/distance support. | Useful for targeted provenance and movement questions; it is not an independent vote. Integration is approximate, speed can be absent, and no general Strava speed provenance or convention was established. |
| Cross-diagnostic relationships | **Contextual.** Compare native supports without flattening to sample verdicts. | Identify redundancy, contradictions and complementary explanations; D3 found descriptive gains, not demonstrated detection/delimitation gains. Retain adverse and ordinary evidence together; no voting or score. |
| Formal episodes, event/reset rules and elaborate stochastic modelling | **Deferred.** No additional native contract proposed. | No proportionate benefit established. Keep uncertain onset, persistence and recovery, gaps and unresolved endings as safeguards, not modelling targets or fabricated boundaries. |

## Candidate activity assessment and classification by exception

1. **Structural eligibility.** Establish the identifiable source revision,
   original full-resolution positional samples and coordinate validity.
   Record ordering and available chronology explicitly. Unavailable or
   structurally invalid samples provide no qualifying position; this is
   not a finding of geographic inaccuracy. Do not repair or interpolate.
2. **Mandatory assessment completeness.** Bind assessment to activity,
   relevant source revision and methodology version. Account for structural
   eligibility, continuity/availability and the declared core checks across
   eligible support. Record required inputs, applicability, material
   limitations and interpretation of findings. A calculation legitimately
   undefined on a zero-time pair can be explicitly accounted for; it is
   not the same as an unrun or failed check. If required coverage or
   interpretation is insufficient, do not establish default acceptance.
   A missing optional contextual diagnostic is recorded, not automatically
   a failure of assessment or reassurance. If it is needed to resolve an
   actionable concern, leave the affected position uncertain (or leave the
   assessment incomplete if affected support cannot responsibly be scoped).
   Completion does not require every measurement to be calculable or every
   observation to pass every diagnostic. A legitimately undefined result must
   be accounted for and distinguished from a failed or omitted mandatory
   assessment operation.
3. **Interpret the exception, not the flag.** Preserve measurement support,
   possible association and separately justified attribution. Unusual
   numerics alone call for interpretation, not withholding. A material,
   sample-associated credibility concern that cannot reasonably be resolved
   can justify withholding as uncertain, but an unexplained numerical finding
   on its own cannot. Rejection requires affirmative
   sufficiently supported evidence against that sample's credibility, not
   merely lack of evidence, a numerical flag, or an unreliable connecting
   pair. Do not invent onset, persistence or recovery boundaries. These are
   conceptual distinctions, not operational criteria.

   Later policy evaluation must measure how often unscoped material concerns
   prevent default acceptance across entire activities and examine whether
   excluding otherwise credible observations is proportionate. F does not
   resolve this by creating a new operational rule.
4. **Record outcome.** A valid completed activity assessment may explicitly
   establish default acceptance for structurally eligible samples. Document
   sample-level exceptions as **uncertain** (material unresolved doubt) or
   **rejected** (supported adverse positional conclusion).
   **Accepted** denotes sufficient credibility, including valid default
   inheritance. **Unreviewed** denotes no valid decision or inheritance;
   missing, incomplete, failed, unavailable or stale assessments cannot
   silently accept samples. A revision or methodology change invalidates
   reliance on a stale assessment until validity is re-established.
5. **Assess connecting geometry separately**, where relevant. Credible
   endpoints can surround an unsupported connection; adverse geometry does
   not automatically disqualify the endpoints.

The explicit comparator accepts **all structurally valid positional
observations without diagnostic assessment**, applying the same resolution
and tile rules to isolate the diagnostic contribution. Subsequent policy
evaluation must show that added effort improves qualification outcomes,
especially false visits, without unduly suppressing genuine coverage.
Individual errors may not affect a tile or may be masked by legitimate
lifetime support. No numerical target or prevalence estimate is proposed.

The [canonical rule](../geographic_calculation_foundation.md) is unchanged:
one accepted full-resolution observation within the tile is sufficient.
Uncertain or rejected positions, connecting geometry, interpolation,
inferred movement and corner clipping cannot establish visitation.

### Source revisions and geographic reconciliation

Immutable research snapshots preserve the evidence and findings for the source
revision originally examined. They do not freeze current canonical source data:
owners may legitimately crop existing or future Strava activities, including
to remove obvious excursions at the beginning or end. Later source amendments
do not retrospectively invalidate findings about the historical revision.

A change affecting positional evidence must invalidate the corresponding
qualification assessment tied to the superseded revision; stale default
acceptance and sample decisions must not carry over as valid. Downstream
implementation and acceptance must demonstrate reliable detection of such
amendments, invalidation, reassessment of revised evidence, reconciliation of
affected activity-level contributions and regeneration of affected canonical
geographic products. Acceptance must demonstrate both additions and removals: a tile
ceases to be visited if its last qualifying observation is removed or ceases to
qualify, but remains visited if other qualifying evidence survives. This is
contribution reconciliation under the unchanged canonical tile rule, not a tile
override. Existing refresh mechanisms are not assumed to meet these requirements.

## Continuous geographic validation and lifetime product requirement

The **first canonical lifetime visited tiles product must support risk-led
manual validation** with traceability to qualifying observations and
activities. Single-activity support alone is not a useful high-risk rule:
thousands of legitimate single-visit tiles are expected. Once the actual
population exists, investigate distinct activities, accepted observation
count, maximum boundary penetration, spatial distribution, cadence, movement
context and relationships to the surrounding trajectory.

Distinguish **marginal evidence** (only near-boundary positions) from
**unexpected evidence** (e.g. three positions 180 m inside despite cadence
or trajectory suggesting different support). Deep penetration or high count
is not universally monotonic evidence of credibility. Rank exceptions to
expected relationships only after examining the real product population;
F defines no thresholds, scores, weights or calibrated probabilities.
Review priority never removes a canonical visit. Corrections must revise
governed positional qualification and regenerate derived products, not
override a tile.

- **Retrospective risk-led:** review the most vulnerable canonical visits
  against contributing observations and activities. Evaluate whether the
  ranking surfaces questionable visits and refine prioritisation.
- **Prospective:** compare planned route, actual executed movement, recorded
  positions and qualified tiles on deliberate exploration rides. Plans do
  not establish execution; route knowledge supports visitation where crossing
  is known, not survey-grade position. Preserve boundary uncertainty;
  prioritise false positives and also examine missed tiles.
- **Routine assurance:** periodically review apparently successful outcomes
  and well-supported tiles for systematic failures that exception-led review
  would miss. These are geographic outcome checks, not substitutes for
  independent diagnostic evaluation or qualification-policy evaluation.

## G readiness and owner decisions

G is **ready to scope, not ready to expose the holdout**. First approve the
existing evidence partition gate, freeze algorithms, versions, parameter
identities and interpretations, and reserve independent material for policy
evaluation. Then evaluate only reproducibility, applicability, support
integrity, legitimate flags and misses of the proposed core diagnostics and
a small predeclared set of contextual interpretations that could change
review decisions. No tuning against G or open-ended search; mark any
refinement examples non-independent.

Regression expectations: zero/missing time leaves implied speed undefined;
repetition does not prove a stationary duration; a sparse pair does not
observe its path; Kingston's downstream cancellation is not original FIT
recovery; coherent Cannon Street displacement can be missed; a credible
ordinary pair can be a numerical extreme; shared inputs cannot provide
multiple independent votes. Independent evidence can test whether these
interpretations transfer, not whether default acceptance, withholding,
or tile outcomes improve. Test those later against the structural comparator
as a qualification policy; address real boundary effects and systematic
misses via prospective geographic validation and routine assurance.

Remaining policy decisions: minimum acceptable assessment coverage; what
constitutes material doubt, sufficient sample-specific attribution and
evidence sufficient for rejection; when to invoke contextual diagnostics;
operational thresholds; handling of unbounded concerns; and how to evaluate
qualification benefit against accepting all structurally valid observations.
Conceptual acceptance does not approve operational qualification policy.

At F acceptance, G was next proposed, uncommissioned and unstarted.
The later [programme closure](gps-diagnostic-research-programme-closure-001.md)
superseded standalone G and transferred its evaluation objectives. The evidence
partition,
diagnostic freeze, evaluation questions and acceptance approach require
separate owner approval before independent evidence is exposed. E stays
superseded. After diagnostic research closure and before production
qualification implementation, the
backlog requires separate repository rationalisation to retain justified
reusable capabilities, tests and documentation while preserving historical
findings, decisions, counterexamples, limitations, traceability and
reproducibility. No inventory, archival migration or deletion is authorised
by F.
