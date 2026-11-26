# GPS diagnostic evidence contract

Version: `gps-diagnostic-evidence-v1`

Status: G3B.3B research contract owner accepted 22 November 2026

This contract represents inspectable diagnostic evidence. It does not represent
positional credibility, qualification, a composite score or production policy.
All measurements come from the accepted G3B.3A foundation.

## Grain and identity

Each row identifies a versioned diagnostic and one activity-level, segment-level
or sequence-level evaluation. Segment rows retain original `from_sample_index`
and `to_sample_index`. Sequence rows retain inclusive start and end sample
references. Canonical activity identity is preserved as character data so large
identifiers are not rounded.

The contract records:

- contract, diagnostic and research versions;
- diagnostic family, name and grain;
- activity and original observation/segment references;
- conceptual evidence state and applicability reason;
- measured characteristics used by the diagnostic;
- interpretation, missing evidence and contradictory evidence;
- every exploratory parameter value; and
- known scientific limitations.

## Evidence states

| State | Meaning |
|---|---|
| `POTENTIALLY_ADVERSE` | The recorded characteristic provides adverse evidence about the stated measurement or connecting geometry. It is not an endpoint attribution or qualification. |
| `LEGITIMATE_BEHAVIOUR_CONSISTENT` | The evidence is consistent with a legitimate explanation at the stated exploratory settings. It does not establish positional accuracy. |
| `CONTRADICTORY_OR_AMBIGUOUS` | Multiple materially different explanations remain compatible with the evidence, or diagnostics conflict. |
| `UNINFORMATIVE` | Required evidence is missing, undefined, below a declared descriptive scale, or absent. It is not reassurance. |

No state maps to `ACCEPTED`, `UNCERTAIN`, `REJECTED` or `UNREVIEWED`.
Consumers must retain each diagnostic independently and must not collapse rows
into a score.

## Families

- **A — spatiotemporal discontinuity:** segment elapsed time, displacement and
  implied speed remain visible together. Long gaps never assert a path or mode.
- **B — coordinate repetition:** exact runs retain timestamp, reported-distance
  and following-movement context; the recording mechanism remains unknown.
- **C — speed and movement plausibility:** segment speed and adjacent change can
  provide adverse connecting-geometry evidence; plausible values are weak.
- **D — directional sequence:** three-segment patterns retain movement scale,
  paired changes and directional return. Legitimate road geometry remains an
  explicit counterexample.
- **E — distance consistency:** local geographic/reported disagreement is
  recorded without choosing either measurement as truth.

The reference parameter set used for the calibration comparison is an
inspectable research setting, not a validated default. Alternate settings are
reported separately. Calculation tolerances remain distinct from these
exploratory references.

No database schema, persistence contract or production interface is established
by G3B.3B.

## Representation provenance

Diagnostic evidence describes the supplied representation, not an unobserved
original recording. `measured_characteristics` and research lineage must retain
whether evidence came from FIT, Strava Raw, canonical Silver or another declared
representation. A value supplied by upstream reconstruction must not be called a
directly recorded device observation.

The Kingston FIT provenance investigation found that the accepted Strava
Raw/Silver discrepancy excursion is not present in the same form in the original
FIT. This preserves rather than invalidates the G3B.3B finding: it remains a
valid diagnostic description of Strava Raw/Silver. The finding constrains future
causal interpretation and cumulative-discrepancy research.

The accepted cross-activity study requires two independently inspectable
dimensions in future research evidence: representation provenance (retained
original position, supplied downstream, missing original position or unknown)
and positional credibility. These are conceptual research distinctions, not
authorised database fields or enumerations. Cannon Street shows inaccurate but
retained FIT positions; the ordinary control shows a FIT-native numerical
inconsistency during credible movement; and the car-park case shows geographic
recovery while accumulated discrepancy persists. Diagnostic evidence must not
infer one dimension from the other.

Speed-derived research evidence must retain the original speed representation,
integration convention, endpoint lineage, elapsed time, timer state, continuity
eligibility and reason for unavailability. It is contextual measurement evidence,
not a position reconstruction or credibility outcome. The three pairwise signed
differences among geographic, reported and integrated-speed distance are
algebraically related and must not be presented as independent votes.

## Whole-recording cumulative disagreement

Research cumulative evidence should declare its interval population, timer
log coverage, sequence breaks, denominator and any separate endpoint treatment.
Aggregate contributions across sequences without drawing a connected trajectory.
Unknown timer state is not evidence of uninterrupted operation. See the
[G3B.3C.1 closure record](reviews/gps-cumulative-disagreement-g3b3c1-001.md).

## Local cumulative disagreement and temporal structure

For research sign-order comparisons report fixed-zero sequence-conditioned
expectations, eligible adjacencies, observed and expected counts, the frequency
difference in percentage points, and O/E where defined. Keep comparable support,
sparse endpoints and cadence explicit; these are not qualification outcomes. See the
[G3B.3C.2 closure record](reviews/gps-local-cumulative-disagreement-g3b3c2-001.md).
