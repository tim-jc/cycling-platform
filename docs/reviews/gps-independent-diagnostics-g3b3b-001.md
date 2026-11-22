# GPS independent diagnostics G3B.3B 001

Date: 2026-11-22

Status: Owner-accepted and closed

Accepted: 2026-11-22

## Baseline and evidence

- Accepted baseline: `061c961854f25ffe5f03bf932729e07d5bfd2d28`.
- G3B.3A measurement semantics and coincident-bearing correction are unchanged.
- All 24 accepted G3B.2A manifest entries passed before analysis.
- Sixteen calibration-only evidence windows were evaluated.
- Original evidence, research decisions and governed labels remain unchanged.
- The independent holdout was not inspected.

## Implementation

Five pure, independently callable diagnostic families consume only G3B.3A
measurement outputs. Their shared evidence contract preserves activity and
sample lineage, measured characteristics, explicit parameters, applicability,
missing and contradictory evidence, interpretations and limitations.

The reference evaluation produced 3,311 diagnostic evidence rows. They remain
independent rows; no composite score, qualification outcome or positional truth
claim is produced. Synthetic tests cover ordinary, adverse, ambiguous, missing
and degenerate behaviour. Calibration evaluation covers supportive findings,
missed disturbances and legitimate counterexamples.

## Research artefacts

External package:

`~/Documents/Cycling/audits/gps-independent-diagnostics-g3b3b-v1-2026-11-22`

It contains versioned findings, a case matrix, parameter sensitivity, a
counterexample register, four portable SVG views, a summary, an immutable input
lineage manifest and a ten-entry SHA-256 output manifest. The input manifest pins
the accepted Platform revision and all three source evidence manifests.

## Validation

- Focused GPS, measurement, extraction, prototype, reconciliation and diagnostic
  tests passed without warnings.
- Repository smoke checks, R parse checks and `git diff --check` passed.
- The full suite reached only the four documented baseline failures: two mutable
  Explorer checkout revision checks and two legacy test-isolation failures. No
  G3B.3B test failed.
- No `Rplots.pdf`, generated evidence or temporary research output exists inside
  the repository.

## Boundaries

G3B.3B does not select thresholds, infer qualification, model cumulative
discrepancy excursions, create diagnostic episodes, inspect holdout evidence or
integrate with production. G3B.3C has not commenced.

## Owner acceptance

The owner formally accepted and closed G3B.3B on 22 November 2026. Acceptance
covers the five independent diagnostic families, shared inspectable evidence
contract, synthetic and calibration evaluation, explicit counterexamples and
uninformative findings, parameter-sensitivity research, and reproducible
scientific artefacts.

No diagnostic threshold, qualification rule or operational classification was
approved. Directional scale sensitivity, stationary-versus-frozen repetition,
spatiotemporal discontinuities, cumulative discrepancy behaviour and
cross-diagnostic contradictions remain open research questions. The four known
baseline test failures remain separately scoped technical debt. G3B.3C remains
uncommenced and requires separate authorisation.
