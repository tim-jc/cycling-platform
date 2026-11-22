# G3B.3B parameter sensitivity and counterexample register

All values below are exploratory descriptive settings. None is selected as a
threshold or default policy.

| Family | Settings compared | Observed sensitivity | Essential counterexamples |
|---|---|---|---|
| Spatiotemporal | Gaps 30/60/300 s; short interval, displacement and speed retained separately | Ambiguous gap rows: 13/10/6 | Coffee stop, cycling before restart, ferry, sparse recording, credible endpoints around rejected geometry |
| Repetition | Minimum runs 2/3/5 observations; reported change and following displacement retained | Longer settings suppress shorter duplicate/stationary sequences | Legitimate stationary recording, exact duplicates, positional variation while stationary, frozen position with increasing reported distance |
| Speed | Speed references 15/25/40 m/s and speed-change references 5/20/40 m/s | Speed-only changes were masked by the change reference in these windows; adverse rows changed 28→11→9 when the change reference varied | High-speed descent, stop/restart, Kingston reacquisition, plausible displaced Cannon Street sequence |
| Direction | Minimum displacement 0.5/2/5 m; turn references 30/60/120° | Uninformative rows rise 119→156→420 with scale; ambiguous rows fall 142→75→33 as turn reference rises | Hairpins, roundabouts, junctions, straight roads, stationary jitter, paired excursions |
| Distance consistency | Absolute discrepancy 2/10/25 m; relative discrepancy 0.1/0.25/0.5 | Ambiguous rows change 34→13→13 and 51→36→13 | Credible isolated discrepancy, Kingston divergence, office agreement during error, numerical recovery before geographic recovery |

The parameter grid exists to expose instability and competing explanations. It
must not be optimised against owner labels. The calibration cases are selected
scientific contrasts, not a representative evaluation population.

Outstanding controls include source/device stratification, broader legitimate
high-speed movement, more independently established route geometry and evidence
partitioning before any holdout evaluation.
