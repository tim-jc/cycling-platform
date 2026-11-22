# G3B.3B independent diagnostic empirical evaluation

Date: 2026-11-22

Status: calibration-only research awaiting owner acceptance

The evaluation uses 15 immutable Stage 2C cases and the supplementary office
onset case. All 24 accepted G3B.2A manifest entries passed before analysis. The
independent holdout was not inspected. Counts describe deliberately selected
research windows and are not prevalence, sensitivity or specificity estimates.

## Family A — spatiotemporal discontinuity

At the 60-second descriptive gap reference, 10 segment rows were ambiguous, 819
were consistent with ordinary behaviour and one short-interval movement row was
potentially adverse. The ambiguous rows include legitimate stops and gaps with
credible endpoints as well as unreliable connecting geometry. Reducing the gap
reference to 30 seconds yielded 13 ambiguous rows; increasing it to 300 seconds
yielded six.

The diagnostic correctly keeps elapsed time, displacement and speed together,
but cannot distinguish a coffee stop, cycling before recording resumes, ferry
travel or another interruption. The 911-second segment 6239→6240 remains
ambiguous despite credible endpoints. Kingston 1471→1472 provides adverse
short-interval movement evidence, but no endpoint attribution.

## Family B — coordinate repetition

Exact runs are separated into identical-time duplicates, advancing-time
stationary sequences, reported-distance contradictions and repetition followed
by displacement. The accepted initial repetition in activity `31722499` remains
consistent with legitimate behaviour. Absence of a qualifying run is explicitly
uninformative rather than affirmative evidence.

Run-length settings of two, three and five observations materially change which
runs remain visible. Repetition alone cannot distinguish legitimate stationary
behaviour, duplicated records or a frozen receiver. Minor positional variation
also defeats an exact-repetition diagnostic even when an athlete is stationary.

## Family C — speed and movement plausibility

The calibration reference setting produced 11 potentially adverse segment rows,
797 ordinary rows and 22 rows with undefined implied speed. Kingston’s recovery
and the office 5392→5393 jump are adverse for their connecting geometry. Cannon
Street’s sustained displaced sequence and the office onset/recovery boundaries
largely retain plausible speeds, demonstrating important missed positional
disturbances.

Plausible speed is weak evidence. High-speed and speed-change settings are
reported independently because one can dominate the other. Changing the speed
reference alone from 15 to 40 m/s did not alter the 11 adverse rows because the
speed-change reference still identified them. Changing that reference from 5 to
20 to 40 m/s reduced adverse rows from 28 to 11 to nine. Legitimate descending
and irregular sampling remain required future controls before any operational
reference could be considered.

## Family D — bearing and directional behaviour

Three-segment sequence evaluation produced 75 ambiguous patterns, 567 coherent
patterns and 156 uninformative patterns at the reference movement scale. The
movement-scale setting materially changes applicability: 119 uninformative rows
at 0.5 m, 156 at 2 m and 420 at 5 m. Changing the turn reference from 30° to
120° reduced ambiguous patterns from 142 to 33.

Paired departure-and-return patterns are inspectable, but hairpins, roundabouts,
junctions and legitimate deviations are indistinguishable without route context.
Very short displacements frequently make direction uninformative. Kingston’s
sustained uniform direction is locally coherent despite geographic drift; the
office onset has no compelling directional signature. Directional return is not
the same as restored geographic alignment.

## Family E — distance consistency

The reference setting produced 13 ambiguous disagreements, nine potentially
adverse stagnation rows and 808 locally agreeing rows. Kingston demonstrates
sustained disagreement followed by abrupt local reconciliation. The office jump
5392→5393 has close geographic/reported agreement despite unreliable geometry.
The accepted activity `989877988` segment 211→212 is flagged by reported-distance
stagnation despite credible endpoints and segment, providing a direct legitimate
counterexample.

Changing the absolute reference from 2 m to 10 m reduced ambiguous rows from 34
to 13; 25 m made no further change in these windows. Relative settings of 0.1,
0.25 and 0.5 produced 51, 36 and 13 ambiguous rows. Agreement and disagreement
remain consistency evidence only. Cumulative excursion, reset and reconciliation
algorithms remain excluded for G3B.3C.

## Overall finding

Every family contributes useful evidence in some cases and fails or produces a
legitimate flag in others. The most scientifically important result is the
continued separation of dimensions:

- numerical normality can coexist with sustained positional displacement;
- numerical anomalies can occur in credible movement;
- credible endpoints can surround unreliable connecting geometry;
- local agreement cannot establish absolute accuracy; and
- missing or undefined diagnostics cannot be interpreted as reassurance.

No diagnostic family is accepted as a qualification rule or preferred combined
signal.
