# G3B.3C.1 — Whole-recording cumulative disagreement closure

Owner-accepted and closed on 26 November 2026, including the subsequent
scientific clarifications. Starting baseline:
`c89d1068a77ca9dcbab67212b96a8e637909720b`. No further empirical work is
required for this increment.

The immutable evidence package is
`~/Documents/Cycling/audits/gps-cumulative-disagreement-g3b3c1-v1-2026-11-26/`.
Its `research_report.md`, `comparison.csv`, sequence and interval tables,
coverage summaries and plots retain the complete results. The clarifications
below supplement that package without amending it. Whole-recording results
refer to original FIT observations only; Strava evidence is focused.

| Recording | Primary pairs / all pairs | Sequences | Signed / absolute (m) | Positive / negative magnitude (m) | Cancellation | Top 1% / 5% absolute share |
|---|---:|---:|---:|---:|---:|---:|
| Kingston | 52,540 / 52,680 | 68 | +670.33 / 2,459.27 | 1,564.80 / 894.47 | 72.7% | 60.9% / 66.7% |
| Cannon Street | 1,293 / 1,304 | 4 | +33.07 / 200.59 | 116.83 / 83.76 | 83.5% | 62.7% / 80.9% |
| Underground car park | 1,471 / 1,541 | 71 | −297.00 / 357.09 | 30.05 / 327.04 | 16.8% | 27.6% / 63.0% |
| Ordinary control | 2,080 / 2,082 | 3 | −11.70 / 167.67 | 77.99 / 89.69 | 93.0% | 30.2% / 52.2% |

Signed disagreement is geographic displacement minus reported-distance
increment. The primary sequence starts at zero and breaks at unavailable
measurements, nonpositive elapsed time, distance resets or known timer-pause
overlap. Calculable endpoint accounting separately includes eligible pairs
across known pauses; it does not turn them into observed routes. Totals across
sequences are aggregates, not connected trajectories. The relative comparison
changes with pair count, eligible elapsed time and distance denominators;
zero denominators are undefined. Neither distance is ground truth.

## Reading clarification

FIT 10420→10421 in activity `15562928333` is the dominant contribution in the
Kingston recording, but it is the Reading gap, not the Kingston tunnel case.
On 23 August 2025 the endpoints were 07:02:14 UTC (51.46670225, −0.90330144)
and 07:04:26 UTC (51.45737395, −0.89853876). No intermediate FIT observation
exists; the existing focus contains five one-second observations on either
side. The 132-second pair spans 1,088.48 m geographically versus 7.11 m
reported, yielding +1,081.37 m. Implied rates are 8.246 and 0.0539 m/s
respectively; recorded endpoint speeds are 5.179 and 7.241 m/s. None describes
movement inside the gap. The prior Platform review accepted both endpoints
and rejected the unobserved connecting geometry.

A manual timer start occurs at the second endpoint, but there is no matching
logged stop for the gap; timer state throughout remains unresolved. The pair
is ineligible for speed integration because the long interval cannot be
represented by endpoint speeds under that analysis. It remains eligible for
primary cumulative accounting: endpoint measurements are calculable and no
positive overlap with a logged timer pause is established. Descriptively
omitting just this pair gives −411.04 m signed and 1,377.90 m absolute for the
recording. This sensitivity is not removal of evidence or an eligibility change.
See `kingston_intervals.csv` and the earlier three-way package's
`reading_gap_intervals.csv` and `timer_events.csv`.

## Car-park clarification

Primary −297.00 m versus endpoint accounting +467.62 m differs by +764.62 m.
Exactly 70 additional pairs overlap logged timer pauses; all contributions
are positive and there is no other eligibility difference. Their positive,
signed and absolute totals are each 764.6152 m; negative magnitude is zero.
FIT 359→360 (39,146 s) contributes +29.8598 m and 363→364 (91 s) +61.8141 m.
The remaining 68 sum to +672.9413 m, or +672.94 m; subtracting rounded displayed
amounts instead gives +672.95 m.

The added pairs span 2–42,411 s, median 25 s. Counts in the descriptive bins
≤10, >10–60, >60–600, >600–3,600 and >3,600 s are 16, 46, 4, 0 and 4.
Removing the two characterised pairs leaves 16, 46, 3, 0 and 3, median 24 s.
These are observation-pair durations, not exact timer-stop durations.

| Largest remaining FIT pairs | Pair duration (s) | Signed contribution (m) |
|---|---:|---:|
| 1130→1131 | 34,351 | +246.11 |
| 1384→1385 | 11,388 | +23.37 |
| 886→887 | 9 | +18.18 |
| 1016→1017 | 36 | +17.61 |
| 938→939 | 8 | +16.31 |

This recording associates timer-pause overlap with positive disagreement on
these pairs. It does not establish a universal relationship, device algorithm,
physical movement history or positional inaccuracy. The retained endpoint
level through reviewed geographic recovery is not ongoing accumulation.
See `underground_car_park_intervals.csv`.

## Interpretation and next gate

Observation continuity describes sample availability and spacing; timer
continuity describes recorded timer state and events; geographic continuity
concerns the intervening path; measurement continuity concerns comparable
support for accumulation. None establishes the others. Missing timer events
do not prove continuous timer operation, and calculable endpoint displacement
does not establish continuously observed movement or credible connecting geometry.

Magnitude, persistence and concentration are distinct. A large accumulated
level can persist after a single contribution without sustained disagreement.
Cancellation describes arithmetic balance on the chosen support; it is not
independent evidence, an established diagnostic candidate, or proof of recovery.
Cannon Street's reviewed displacement is numerically unremarkable, and the
ordinary control's largest eligible absolute contribution occurs in a reviewed
credible pair. Neither counterexample validates the unreviewed background.
These four recordings establish neither population prevalence nor device
effects, and C.1 does not establish incremental utility for detecting
positional inaccuracy.

G3B.3C.2 is pending separate methodological review and authorisation. The
proposed focus is local signed change, absolute disagreement, persistence and
concentration against observation count, elapsed time and both distances, on
explicit common support with sparse endpoint contributions separately visible.
No operational windows, thresholds or preferred normalisation were selected.
The retained audit builder, R analysis and synthetic tests are research-only.
