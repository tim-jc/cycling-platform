# G3B.3C.2 — Local cumulative disagreement and temporal structure closure

Owner-accepted and closed on 26 November 2026, including the subsequent
directional-organisation clarification. Baseline:
`931cf0027e3673ddfa8bedf7f033bb3739c0e89f`.

Immutable evidence:
`~/Documents/Cycling/audits/gps-local-cumulative-disagreement-g3b3c2-v1-2026-11-26/`.
The report, source hashes, sequence/window tables, simulations and plots remain
unchanged. This record supplements the package and corrects its narrative.

## Accepted interpretation

Temporal order adds information beyond the unordered discrepancy distribution:
local trajectories distinguish sustained accumulation, cancelling excursions,
and concentrated individual contributions. Additional descriptive utility was
demonstrated, not additional evidence of positional inaccuracy or improved
disturbance delimitation. Random ordering is a reference for absence of temporal
organisation conditional on the observed values, not a model of geographically
accurate recording. Sampling cadence, shared positional endpoints, legitimate
measurement processes, sparse observations and nonstationarity can all affect
order. Whole-recording summaries obscure different local behaviours.

## Directional organisation clarification

An eligible adjacency contains two consecutive nonzero discrepancies in the
same eligible sequence. Under uniformly random order of the nonzero signs with
zero positions fixed, sequence expected switches are
`A × 2PN / [(P+N)(P+N−1)]`, where A is eligible adjacencies and P/N are
positive/negative counts. No adjacency crosses a zero, unavailable row or
sequence boundary. Sequences without adjacencies add zero to both switch totals
but have undefined individual frequencies. Aggregate rates divide the summed
observed and sequence-conditioned expected counts by summed A. These are not
averages of sequence rates, pooled sign-count expectations, or the unrestricted
permutation medians in the package.

| FIT recording | Positive / negative / exact zero | Sequences total / with adjacency | Eligible adjacencies | Observed / expected switches | Observed / expected frequency | Difference (pp) | O/E |
|---|---:|---:|---:|---:|---:|---:|---:|
| Kingston | 11,975 / 38,865 / 1,700 | 68 / 64 | 49,166 | 15,627 / 16,730.41 | 31.78% / 34.03% | −2.24 | 0.934 |
| Cannon Street | 274 / 901 / 118 | 4 / 4 | 1,155 | 326 / 401.67 | 28.23% / 34.78% | −6.55 | 0.812 |
| Underground car park | 200 / 1,270 / 1 | 71 / 67 | 1,398 | 249 / 306.30 | 17.81% / 21.91% | −4.10 | 0.813 |
| Ordinary control | 531 / 1,457 / 92 | 3 / 3 | 1,950 | 547 / 763.32 | 28.05% / 39.14% | −11.09 | 0.717 |

Using pooled positive and negative counts but the same adjacency totals
instead gives 17,706.25, 413.41, 328.88 and 763.84 expected switches,
respectively. That comparison assumes sign exchangeability across sequences.

**Immutable narrative erratum:** Kingston has 1,700 exact zeros in all
primary sequence rows, not 1,698. Two zeros occur in rows without a defined
sequence expectation. The observed and expected switch counts are unchanged.

| Longest eligible FIT sequence | Positive / negative / zero | Eligible adjacencies | Observed / expected switches | Observed / expected frequency | Difference (pp) | O/E |
|---|---:|---:|---:|---:|---:|---:|
| Kingston 34136–38116 | 663 / 3,269 / 48 | 3,885 | 1,123 / 1,089.51 | 28.91% / 28.04% | +0.86 | 1.031 |
| Cannon Street 614–1305 | 130 / 524 / 37 | 646 | 188 / 206.08 | 29.10% / 31.90% | −2.80 | 0.912 |
| Car park 1457–1542 | 9 / 76 / 0 | 84 | 16 / 16.09 | 19.05% / 19.16% | −0.11 | 0.994 |
| Ordinary control 1–999 (tie) | 253 / 705 / 40 | 940 | 247 / 365.75 | 26.28% / 38.91% | −12.63 | 0.675 |
| Ordinary control 1000–1998 (tie) | 262 / 684 / 52 | 927 | 277 / 371.66 | 29.88% / 40.09% | −10.21 | 0.745 |

Both tied rows contain 998 pairs. The second tied row's sign counts above are
from immutable `rows.csv` (262/684/52), superseding the transcription
264/683/51 in the conversation; transition results are unchanged.

Remaining sequences with defined frequencies (at least one adjacency, not a
new support threshold) show the following variability:

- Kingston: 41 below, one equal, 21 above; median −1.59 pp, middle half
  −6.58 to +1.05 pp. The deficit is spread across sequences; the longest
  offsets it by 33.49 switches.
- Cannon Street: two below, one equal; −11.92 to 0.00 pp. FIT 30–593
  accounts for 56.37 of 75.67 missing switches (about 75%).
- Car park: 37 below, 14 equal, 15 above; median −2.18 pp, middle half
  −8.65 to 0.00 pp. The largest deficit is 6.34 of 57.30; the longest
  contributes just 0.09.
- Ordinary control: both tied longest sequences account for about 99% of the
  deficit. The remaining sequence is also below (−3.50 pp, 83 adjacencies).
  Its stronger aggregate departure is a counterexample to interpreting
  directional clustering as inherently adverse. The ordinary control has
  not been geographically validated throughout.

## Focused cases

- Kingston tunnel: downstream Strava 1459–1472 has twelve negative pairs
  followed by a large positive contribution (about 90.4 m absolute,
  +1.485 m net). Original FIT positions are unavailable across the gap, so
  there is no corresponding continuous FIT cancellation trajectory.
- Reading: FIT 10420→10421 remains an eligible sparse endpoint pair. It
  supplies over 99.99% of focus absolute disagreement. Detrended excursion
  is about 492 m versus 786 m under free order; holding duration positions
  fixed gives a reference median about 492 m. This sensitivity isolates the
  placement of one contribution, not sustained disagreement. Timer state
  remains unresolved; accepted endpoints and rejected connecting geometry
  are unchanged.
- Cannon Street: reviewed displacement and recovery lack a compelling local
  temporal signature; individual statistics do not establish a geographic
  event boundary.
- Car park: the 70 pause-overlapping endpoint pairs (+764.62 m) remain a
  separate population; they do not constitute continuous movement.
- Ordinary control: the reviewed credible pair accounts for about 91% of
  local absolute disagreement. Numerical concentration is not a causal
  explanation or a positional assessment.

## Candidate disposition and owner gate

Retain local signed and absolute disagreement, largest-pair share, cumulative
trajectory and excursion descriptions, and observed versus expected sign
changes. For research comparisons, provisionally lead with the percentage-point
frequency difference and show eligible adjacency count, observed and expected
counts, and O/E where defined. Small support makes frequencies coarse; strong
sign imbalance can make O/E unstable. A zero expectation leaves O/E undefined,
and a zero difference can be uninformative in one-sign sequences. Zero positions
and sequence boundaries affect both measures, and index adjacency is not
fixed elapsed time. Cancellation and run lengths remain descriptive supports;
serial correlations and permutation comparisons remain research context.

More elaborate stochastic modelling is not justified without evidence of
additional utility. Prioritise whether these compact measures complement other
diagnostic families and contextual evidence. Comparable support, sparse-pair
treatment, count versus clock scales, cadence/movement conditioning,
exchangeability, legitimate dependence and positional utility remain unresolved.
No operational descriptor, window, threshold, support cutoff, zero policy or
reference model was selected.

The current plan still lists rolling-window, event-driven excursion and
near-zero-reset approaches jointly, without individual C.3–C.5 assignments.
For separate owner approval, consider consolidating their shared support
definitions and comparison harness with C.2 and G3B.3D. C.2 explored disjoint
windows, not rolling windows; it described excursions, not event detection or
reset rules. Consider deferring separate event/reset or stochastic prototypes
until cross-family evidence identifies a concrete unresolved need. These are
proposals only: no increment is removed, closed or commenced.
