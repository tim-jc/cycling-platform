"""Extract traceable, unscored comparisons from the accepted D2 package."""
import json
import runpy
import shutil
import sys
from pathlib import Path

d2 = runpy.run_path("scripts/audits/build_gps_diagnostic_interactions.py")
rows, write, digest = (d2[k] for k in ("rows", "write", "digest"))
D2 = "gps-diagnostic-interactions-g3b3d2-v1-2026-11-26"
CASES = {
    # Pair ranges, review references, and separate representation context.
    "kingston": ((1459, 1472), ("contextual_findings:4", "disturbance_boundary_recovery_register:6"),
                 ("C2:9183",), ("C2:9181", "C2:9182", "C2:9184")),
    "cannon": ((86, 109), ("contextual_findings:2", "disturbance_boundary_recovery_register:4"),
               (), ("C2:9187",)),
    "control": ((785, 786), ("contextual_findings:6",), (), ("C2:9192",)),
    "repetition": ((1, 20), ("contextual_findings:8",), (), ()),
    "car_park": ((357, 370), ("contextual_findings:13", "disturbance_boundary_recovery_register:15",
                              "disturbance_boundary_recovery_register:16"), (),
                 ("C2:9188", "C2:9189", "C2:9190", "C2:9191")),
    "sparse_credible": ((5857, 5858), ("contextual_findings:9",), (), ()),
}


def nested(row, support):
    ids = set(map(int, row["support_ids"].split()))
    return bool(ids) and ids <= support


def compare(case, spec, findings, pairs, reviews, windows):
    (lo, hi), review_ids, downstream, separate = spec
    f = [r for r in findings if r["d2_case"] == case]
    p = [r for r in pairs if r["case"] == case]
    # Match only within request/representation; all native supports remain visible.
    ids = {r["evidence_id"]: r for r in f}
    support = set(range(lo, hi + 1))
    selected = [r for r in p if lo <= int(r["pair_from"]) < int(r["pair_to"]) <= hi]
    if not selected:
        raise ValueError(f"No focus pairs: {case}")
    for r in p:
        for column in ("spatiotemporal_row", "distance_row", "speed_row"):
            key = r[column]
            if key and key not in ids:
                raise ValueError(f"Unresolved native support: {key}")
    # D2 accepted D1's checked Kingston mapping; no new cross-product match.
    for k in downstream:
        w = windows[k]
        if (case != "kingston" or w["representation"] != "STRAVA_RAW_AND_SILVER"
                or (int(w["from"]), int(w["to"])) != (lo, hi)):
            raise ValueError(f"Unmatched downstream window: {k}")
    if any(windows[k]["representation"] != "ORIGINAL_FIT" for k in separate):
        raise ValueError("Expected separate FIT context")
    return dict(case=case, focus=[lo, hi], review=[reviews[k] for k in review_ids],
                pair_only=selected, request_neighbourhood=p, native_findings=f,
                nested_direction=[r["evidence_id"] for r in f
                                  if r["diagnostic_family"] == "D_DIRECTION" and nested(r, support)],
                overlapping_direction=[r["evidence_id"] for r in f
                                       if r["diagnostic_family"] == "D_DIRECTION"
                                       and not nested(r, support)
                                       and set(map(int, r["support_ids"].split())) & support],
                matched_temporal=[windows[k] for k in downstream],
                separate_fit_context=[windows[k] for k in separate])


def build(audits, out):
    src = audits / D2
    b = audits / d2["PACKAGE"]
    inventory = []
    for base, manifest, expected in ((src, src/"file_manifest.csv",14),
                                     (b, b/"file_manifest.csv",13),
                                     (audits, b/"source_hashes.csv",32)):
        entries = rows(manifest)
        if len(entries) != expected or len({r["path"] for r in entries}) != expected:
            raise ValueError(f"Unexpected input scope: {manifest}")
        inventory.append(dict(path=str(manifest.relative_to(audits)), sha256=digest(manifest)))
        for r in entries:
            f = base / r["path"]
            if digest(f) != r["sha256"] or ("size_bytes" in r and f.stat().st_size != int(r["size_bytes"])):
                raise ValueError(f"Input mismatch: {f}")
            inventory.append(dict(path=str(f.relative_to(audits)), sha256=r["sha256"]))
    findings = rows(src/"selected_diagnostic_rows.csv")
    pairs = rows(src/"pair_context.csv")
    reviews = {r["review_id"]:r for r in rows(src/"review_index.csv")}
    windows = {r["window_id"]:r for r in rows(src/"d1_local_windows.csv")}
    packet = [compare(k,v,findings,pairs,reviews,windows) for k,v in CASES.items()]
    out.mkdir()
    with (out/"case_evidence.json").open("x") as f:
        json.dump(packet,f,indent=2)
        f.write("\n")
    write(out/"source_hashes.csv", list({r["path"]:r for r in inventory}.values()))
    for p in (__file__, "scripts/audits/build_gps_diagnostic_interactions.py",
              "scripts/audits/build_gps_comparable_evidence.py",
              "tests/audits/test_build_gps_incremental_utility.py"):
        shutil.copyfile(p,out/Path(p).name)


if __name__=="__main__":
    if len(sys.argv)!=3:
        sys.exit("Usage: build_gps_incremental_utility.py AUDITS NEW_OUTPUT | --manifest OUTPUT")
    if sys.argv[1]=="--manifest":
        root=Path(sys.argv[2])
        write(root/"file_manifest.csv",[dict(path=p.name,size_bytes=p.stat().st_size,sha256=digest(p))
            for p in sorted(root.iterdir()) if p.is_file() and p.name!="file_manifest.csv"])
    else:
        build(*(Path(s).expanduser() for s in sys.argv[1:]))
