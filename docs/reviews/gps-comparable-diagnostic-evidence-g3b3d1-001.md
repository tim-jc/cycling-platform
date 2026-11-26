# G3B.3D1 — Comparable diagnostic evidence

26 November 2026 · Owner-accepted and closed · Baseline
`ecafbe8c4c1020df1abb7e500560758e8c806314`

The versioned package is
`~/Documents/Cycling/audits/gps-comparable-diagnostic-evidence-g3b3d1-v1-2026-11-26/`.
D1 indexes accepted evidence without recomputing diagnostic measurements or
testing combined utility. The population is the existing 16 G3B.3B requests
and the accepted C.2 focus and clock/count coverage tables. No label, numerical
reference, eligibility, source recording or prior evidence package changed.

## Support and comparability

| Evidence family | Native support | Dependency and comparison limit |
|---|---|---|
| Observation and geographic review | One source observation or an explicitly reviewed contextual range | Review context may associate with diagnostic support; only an observation-level review addresses that observation. A reviewed range is not bulk acceptance. |
| Spatiotemporal discontinuity | Pair | Endpoint coordinates and elapsed time support displacement and implied speed; an endpoint pair does not observe an intervening route. |
| Exact positional repetition | Run; the next observation supplies following displacement where available | Coordinates, time and reported-distance endpoints; a no-run result covers the evaluated request window, not the whole activity. Repetition may mean stationary behaviour, freezing or duplicate recording. |
| Implied speed and change | Pair for speed, triplet when finite prior-pair change is used | Shares displacement and timing with spatiotemporal evidence. Prior support is retained even when change is undefined. |
| Paired directional behaviour | Three pairs/four observations | Bearings and displacement share coordinates with the other families; directional coherence is not route alignment. Do not confuse three pairs with a three-observation triplet. |
| Local distance consistency | Pair | Geographic minus reported distance; signed, absolute and relative quantities are related rather than independent. |
| Cumulative magnitude, concentration and temporal order | Eligible sequence, local window or recording aggregate as originally defined | Derives from the same signed pair measurements; mixed-support summaries do not corroborate themselves. Cancellation and reference ranks are descriptive, not qualification. |

The matrix retains all 3,311 findings, including 3,008 legitimate-behaviour-
consistent rows at the accepted exploratory settings. It records 22 rows with
unavailable implied speed, 156 direction/scale-insufficient results (a native
reason spanning degenerate measurement and insufficient scale), five no-run
results, and 120 interpretable adverse or ambiguous rows. These are evidence
rows, not independent observations or frequencies of geographic error.
Ordinary behaviour is available for comparison but is not presumed credible.
Missing evidence is not a negative result or reassurance.

Source request and exact observation IDs define native support, with count and
actual elapsed span. C.2 pair-count windows are not converted to elapsed-time
windows; elapsed bins need both recorded boundaries and do not split a pair,
interpolate or bridge unavailable support. The original C.2 window coverage
table is included to expose cadence and loss of comparable windows. Pair
duration and timer or eligibility gaps remain distinct from elapsed span,
geographic continuity and measurement continuity. Full C.2 sequence/scale
tables remain in their immutable source and are pinned in the input hashes.

## Worked comparisons

- **Kingston downstream success:** Thirteen Strava/Platform pairs are verified
  against frozen coordinates, elapsed differences, reported increments and
  provenance displacement/discrepancy. The pair links expose 26 exact A/E
  measurements and 13 speed rows with additional context. At 1471→1472,
  spatiotemporal and speed evidence repeat the same 56.54 m in one second;
  distance mismatch also uses that displacement, with reported distance as an
  additional input of unresolved independence. Triplet speed change is not
  the same support as that pair. The cancelling window adds order, not an
  independent geographic measurement. Of 64 support-to-window links, 49 are
  exact/contained and 15 are partial overlaps, not common support.
- **Kingston original FIT failure:** Missing positions prevent a continuous
  FIT trajectory, and matching ordinal values do not identify the same
  observations across FIT and Platform products. The FIT rows are retained
  separately as representation context, never merged with downstream rows.
- **Reading sparse endpoint:** A 132-second FIT pair is calculable under the
  accepted cumulative rule but supplies no intervening path. The review
  separately accepts the two Platform endpoints and rejects connecting
  geometry. Reading has no G3B.3B request in this package, so no fabricated
  cross-family result is emitted.
- **Cannon Street and ordinary control:** Existing reviews provide contrasting
  cases: numerically ordinary displacement at Cannon Street and a credible
  785→786 segment with substantial discrepancy in the ordinary control.
  Platform and FIT values remain separate even where ordinal IDs coincide.
  The review applies only to its recorded support, not the remainder of a ride.
- **Car park and repetition controls:** Timer-pause endpoint contributions
  cannot become continuously observed pairs; compare retained eligible blocks
  separately. Exact-position runs may include an adjacent movement input;
  attaching every run measurement to one observation would hide that support.

## Accepted recommendation and remaining gate

There is enough comparable evidence to justify a bounded D2, subject to
separate owner authorisation. Start with the verified Kingston downstream
support and within-request Platform cases for the ordinary control, Cannon
Street and repetition/interruptions. Ask (1) which conclusions change after
accounting for shared displacement, timestamps or pair order, and (2) whether
local context changes the interpretation of reviewed contradictions without
requiring a common scale or a larger population. Keep Reading and original
FIT contrasts as separate context where a defensible cross-product match is
absent. Stop if comparable reviewed contrasts are too sparse. No combined
score, attribution rule, qualification threshold, new evidence or D2 analysis
is authorised here.

Acceptance by exception is a conceptual representation only: a valid,
completed activity assessment tied to methodology and source revision must
explicitly establish default acceptance before samples without exceptions can
inherit it. D1 does not show that such an assessment can yet be made reliably.
D1 did not establish incremental positional diagnostic utility, qualification
criteria, thresholds or operational classification logic. D2 has not been
commissioned.

## Reproduction

From the repository root, use Python 3.9+ (standard library only):
`python3 -B scripts/audits/build_gps_comparable_evidence.py AUDITS NEW_OUTPUT`.
Source manifests pin consumed bytes, including the three G3B.3B upstream
manifest identities. The builder writes a fresh directory and does not
overwrite. The package contains diagnostic and review indexes, association
links, focused pair/window support, availability and hashes; row identifiers
refer to physical line numbers in the frozen CSV (header is line 1).
`--manifest OUTPUT` seals the package after including this review record.
Synthetic tests exercise native support, no bridging, relation and availability.

During D1 verification, two builds produced byte-identical outputs and all
three targeted tooling tests passed. The immutable package records 13 output
manifest entries and 32 input hashes. This repository closure record supersedes
the pending-review status in the frozen package report without modifying it.
