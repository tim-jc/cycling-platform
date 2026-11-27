# G3B.3D3 — Incremental positional utility

27 November 2026 · Pending owner review · Baseline
`1f3748ea04cc382c014b5620cb5a1c7ee353f08e`

**Repository closure — 27 November 2026.** D3 is owner-accepted and closed.
The owner superseded E on proportionality grounds, not as empirical completion.
The [research plan](../gps_qualification_g3b3_research_plan.md#g3b3e--diagnostic-episode-modelling)
records which safeguards transfer to F, which questions suit prospective
validation and which formal modelling objectives are deferred. F is next
proposed but not commissioned; G is unstarted. Independent diagnostic and
qualification-policy evaluation remain distinct.

The six known retrospective calibration contrasts were not an independent
evaluation. Incremental positional utility, a basis for activity-level
default acceptance and consequential tile-error prevalence remain unresolved.
All five methodological principles and the canonical tile rule are unchanged.
This notice supersedes the pending status and recommendation in the frozen
report below without altering the evidence or empirical findings.

Two research builds matched byte-for-byte before sealing, and all seven
targeted D1–D3 tooling tests passed. Closure verified seven D3 entries,
14 D2 entries, 13 D1 outputs and 32 pinned inputs without rerunning builds,
tests or empirical comparisons.

Evidence package:
`~/Documents/Cycling/audits/gps-incremental-positional-utility-g3b3d3-v1-2026-11-27/`.

## Comparison protocol and limitations

Compare first the individual A (spatiotemporal), C (implied movement)
and E (distance consistency) findings, then their joint reading on the
same pair anchors. The C speed-change term is extra prior-pair support,
not pair-only evidence. Add native directional windows only where their
full support is nested; crossing windows and the surrounding request
remain context, not observations with identical support or reviewed
credibility. Add the verified downstream Kingston temporal window without
transferring original FIT measurements into Platform evidence. Keep all
unavailable results and existing evidence states.

In a qualitative dependency-removal check, read implied speed only once
as displacement divided by time, and distance disagreement as the same
displacement compared with reported distance. Treat signed, absolute,
relative, cumulative and concentration summaries of the same discrepancies
as related descriptions, not votes. Directional pattern and ordering may
provide complementary information, but share source positions and pairs.
The comparisons below state what remains after removing repeated
interpretations; no measurements were altered or rescored.

This is a retrospective, unblinded comparison of six already reviewed
D2 contrasts. Knowledge of their outcomes informed case and window
selection and interpretation. It is not independent evaluation, prospective
validation, or a prevalence or accuracy estimate. No new references, labels,
tolerances, scales, qualification criteria or thresholds were selected.

## Direct comparisons

| Reviewed case | Individual and pair-only reading | Added context after removing duplicate evidence | Detection, delimitation and specificity |
|---|---|---|---|
| Kingston downstream 1459–1472 | At 1471→1472, A and the pair-speed part of C repeat 56.54 m in 1 s. E compares the same displacement with 10.60 m reported (+45.94 m). The preceding twelve pairs are ordinary at E's settings. | Eleven nested directional windows are ordinary at the research settings, including across the rebound. The verified temporal window C2:9183 has +1.485 m signed and 90.40 m absolute disagreement; those unordered summaries and the 50.8% largest-pair share do not show that 12 negatives preceded the rebound. That order survives dropping duplicate flags. It describes downstream accumulation and cancellation, not independent corroboration. Original FIT positions remain unavailable across the gap. | Pair evidence already highlights the rebound; context explains the preceding numerical phase, but does not independently detect geographical displacement there. The rebound coincides with reviewed recovery at 1472, without establishing onset, recovery or endpoint responsibility from measurements. |
| Cannon Street 86–109 | All 23 A/C/E pair anchors are ordinary, including the 21 wholly inside the reviewed displacement and the two boundary pairs. C's change term is not identical pair support. | All 21 directional windows nested in 86–109 are ordinary. The surrounding request contains directional ambiguity before this interval, not a repeatable signature for it. Original FIT 87–110 is separate representation context. Removing shared-input readings leaves no compelling extra signal. | Miss: both presence and the reviewed entry/recovery remain inconspicuous. Numerically ordinary neighbours do not establish credible surrounding positions. |
| Ordinary control 785→786 | A/C/E remain ordinary under existing settings, but +8.12 m is directly visible in E, over 8 s with 58.02 m geographic and 49.90 m reported. | No directional result is nested in a single pair. The same-request context described by D2 puts this against 0.045 m median absolute disagreement across the other 60 pairs. The separate FIT focus is dominated by one pair (~91%); it is not common support. After removing redundant speed and displacement descriptions, the surviving gain is recognising an isolated numerical step, not assigning a cause. | The reviewed pair is credible. Promoting its numerical prominence to an adverse positional result would undermine specificity. Neither the underlying cause nor the credibility of the rest of the recording is established. |
| Correct repetition 1–20 | Nineteen anchored speeds are undefined with zero elapsed time, not evidence of no movement. | All 17 nested directional windows are uninformative. The repetition row's following-movement input extends to 21 and is kept separate from the reviewed run. Repeated coordinates and timestamps establish recorded repetition without establishing measured stationary duration. | Movement-context clarification only. Does not identify receiver behaviour or a positional disturbance; retain the existing geographically credible control. |
| Car park 357–370 | Long endpoint intervals at 359→360 and 363→364 have low implied speed but substantial disagreement (Platform +29.96 and +61.74 m). The pair context already distinguishes these from continuous motion. | Eleven nested direction windows include four ambiguous and one uninformative result. They do not supply a geographic boundary. The separate FIT pause population supports interpretation of availability and timer continuity only, not a positional identity join. The small Platform discrepancies at 365→366 and 369→370 remain ordinary. | Context distinguishes interruption from continuously observed disturbance but does not distinguish the independently reviewed broad agreement at 366 from full reacquisition at 370. Low implied speed is not exculpatory. |
| Credible sparse 5857→5858 | A flags a 284 s gap with 17.70 m displacement; E agrees with 17.80 m reported. C's 0.062 m/s is the same displacement divided by elapsed time. | No directional or temporal result is nested on this pair. Surrounding geographic review supports credible positions; the context cannot establish waiting or the route within the gap. Reading remains separate, with independently reviewed endpoints and rejected connecting geometry. | Interpretation of sparse movement, not a detection or boundary improvement. Do not trade specificity for a flag on credible endpoints. |

## Findings and stopping decision

- **Numerical behaviour:** temporal order adds descriptive utility in Kingston
  beyond the rebound and unordered discrepancy summaries. The ordinary
  control's neighbourhood distinguishes a single step from sustained
  disagreement, without explaining its cause.
- **Provenance:** established downstream reconstruction explains why the
  cancelling trajectory cannot be transferred to the original FIT. None of
  these comparisons newly establishes a device-processing mechanism.
- **Movement context:** gaps, missing measurements and repetition prevent
  interpreting sparse displacement as observed motion or zero-duration
  duplicates as measured stationary duration.
- **Detection:** no reviewed positional disturbance was newly identified by
  the context-enriched reading. Cannon Street remains an explicit miss.
  Credible control cases constrain any inference from numerical prominence.
- **Delimitation:** numerical transitions can be described, but no additional
  geographic onset, recovery, or narrowing of affected observations was
  established. Association is not attribution.

The existing calibration cases show descriptive gains, not demonstrated
incremental positional utility after removing duplicated interpretations.
This is bounded evidence, not proof of universal non-utility. There is no
evidence-backed case here that episode modelling would materially improve
tile qualification. Individual errors may not change tiles, and other
activities can independently qualify the same tile. No consequential-error
prevalence or lifetime coverage change was estimated.

**Recommendation for owner decision:** stop combined-utility exploration on
this calibration evidence and supersede E rather than commission formal
episode modelling. This would not mark E empirically completed. If approved,
separately commission F as a synthesis of supported uses, counterexamples
and limitations, not a new weighting or aggregation model. Neither the
roadmap disposition of E nor authorisation for E/F changes here.

After implementation, deliberate exploration rides could help determine
which positional discrepancies actually cause false-positive or missed tile
visits by comparing planned movement, known executed route, recording and
qualified tiles. Periodic successful-outcome checks can expose missed failures.
Route knowledge is tile-visitation reference evidence, not survey-grade
position truth. The existing evidence does not establish a basis for default
activity acceptance or exception classification, and the canonical tile
rule is unchanged.

## Reproduction

From the repository root, run Python 3.9+:
`python3 -B scripts/audits/build_gps_incremental_utility.py AUDITS NEW_OUTPUT`.
It verifies the D2/D1 manifests and the D1 pinned inputs; it exports original
native rows, pair anchors, exact/nested versus overlapping support, frozen
review references and separately indexed FIT context in `case_evidence.json`.
The interpretation above is human-authored, not an automated classification.
Use `--manifest OUTPUT` after copying this report into the new directory to
seal the package. The builder refuses an existing destination.
