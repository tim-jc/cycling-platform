"""D2 descriptive summaries of the frozen D1 calibration package only."""
import runpy
import shutil
import sys
from collections import Counter, defaultdict
from pathlib import Path

d1 = runpy.run_path("scripts/audits/build_gps_comparable_evidence.py")
rows, write, digest = (d1[k] for k in ("rows", "write", "digest"))
PACKAGE = "gps-comparable-diagnostic-evidence-g3b3d1-v1-2026-11-26"
ORDINARY = "LEGITIMATE_BEHAVIOUR_CONSISTENT"
REQUESTS = {
    "kingston": "STAGE2C_EPISODE_15562928333_KINGSTON_REACQUISITION",
    "cannon": "STAGE2C_EPISODE_31690375_INITIAL_ACQUISITION",
    "control": "STAGE2C_STANDARD_ORDINARY_MOVEMENT_44605096_785",
    "repetition": "STAGE2C_STANDARD_START_DUPLICATES_31722499_1",
    "car_park": "STAGE2C_STANDARD_MEASUREMENT_CONTRADICTION_1128729284_363",
    "sparse_credible": "STAGE2C_STANDARD_SPARSE_LOW_MOVEMENT_48062184_5857",
}


def support_region(case, support):
    """Partition Cannon by reviewed bounds, not an algorithmic boundary."""
    if case != "cannon":
        return "REQUEST"
    if max(support) <= 86:
        return "PRECEDING_CONTEXT"
    if min(support) >= 109:
        return "FOLLOWING_CONTEXT"
    if 87 <= min(support) and max(support) <= 108:
        return "WITHIN_DISPLACED_CONTEXT"
    return "CROSSES_REVIEWED_BOUNDARY"


def pair_rows(findings):
    """Same anchors; C speed-change may have extra support and is marked."""
    groups = defaultdict(dict)
    for r in findings:
        family = r["diagnostic_family"]
        if family not in ("A_SPATIOTEMPORAL", "C_SPEED", "E_DISTANCE_CONSISTENCY"):
            continue
        key = r["d2_case"], r["from_sample_index"], r["to_sample_index"]
        if family in groups[key]:
            raise ValueError(f"Duplicate pair family {key} {family}")
        groups[key][family] = r
    result = []
    for (case, a, b), group in groups.items():
        core = dict(case=case, pair_from=a, pair_to=b)
        pair = f"{a} {b}"
        for prefix, family in (("spatiotemporal","A_SPATIOTEMPORAL"),("speed","C_SPEED"),
                               ("distance","E_DISTANCE_CONSISTENCY")):
            row = group.get(family, {})
            core[prefix+"_row"] = row.get("evidence_id","")
            core[prefix+"_state"] = row.get("evidence_state","NOT_PRESENT")
            core[prefix+"_support"] = row.get("support_ids","")
        if any(core[k+"_support"] not in ("", pair) for k in ("spatiotemporal","distance")):
            raise ValueError("A/E support does not match the pair")
        core["speed_native_support"] = group.get("C_SPEED",{}).get("native_support_grain","")
        core["shared_pair_region"] = support_region(case,[int(a),int(b)])
        result.append(core)
    return result


def build(audits,out):
    root = audits/PACKAGE
    manifest = rows(root/"file_manifest.csv")
    inputs = rows(root/"source_hashes.csv")
    if len(manifest)!=13 or len(inputs)!=32:
        raise ValueError("Unexpected D1 input population")
    for base, entries in ((root,manifest),(audits,inputs)):
        for r in entries:
            if digest(base/r["path"]) != r["sha256"]:
                raise ValueError("Input hash mismatch: "+r["path"])
    aliases = {v:k for k,v in REQUESTS.items()}
    selected = []
    for r in rows(root/"diagnostic_matrix.csv"):
        if r["request_id"] in aliases:
            case = aliases[r["request_id"]]
            support = list(map(int,r["support_ids"].split()))
            selected.append(dict(d2_case=case,context_region=support_region(case,support),**r))
    if {r["d2_case"] for r in selected} != set(REQUESTS):
        raise ValueError("Incomplete selected requests")
    pairs = pair_rows(selected)
    # Count co-occurrence, not attribution or independent votes.
    combos = Counter(tuple(r[k] for k in ("case","shared_pair_region","spatiotemporal_state",
                                           "distance_state","speed_state","speed_native_support"))
                     for r in pairs)
    keys = ("case","region","spatiotemporal_state","distance_state","speed_state","speed_native_support")
    summaries = [dict(zip(keys,k),count=v) for k,v in sorted(combos.items())]
    ids = {r["evidence_id"] for r in selected}
    associations = [r for r in rows(root/"review_associations.csv") if r["evidence_id"] in ids]
    review_ids = {r["review_id"] for r in associations}
    relevant_reviews = [r for r in rows(root/"review_index.csv") if r["review_id"] in review_ids]
    out.mkdir()
    write(out/"selected_diagnostic_rows.csv",selected)
    write(out/"pair_context.csv",pairs)
    write(out/"pair_patterns.csv",summaries)
    write(out/"review_associations.csv",associations)
    write(out/"review_index.csv",relevant_reviews)
    for n in ("focused_pairs.csv","local_windows.csv","window_coverage.csv","file_manifest.csv","source_hashes.csv"):
        shutil.copyfile(root/n,out/("d1_"+n))
    for n in (__file__,"scripts/audits/build_gps_comparable_evidence.py",
              "tests/audits/test_build_gps_diagnostic_interactions.py"):
        shutil.copyfile(n,out/Path(n).name)
    print(f"{len(selected)} native findings; {len(pairs)} pair anchors; {len(combos)} pattern rows")


if __name__=="__main__":
    if len(sys.argv)!=3:
        sys.exit("Usage: build_gps_diagnostic_interactions.py AUDITS NEW_OUTPUT | --manifest OUTPUT")
    if sys.argv[1]=="--manifest":
        root=Path(sys.argv[2])
        write(root/"file_manifest.csv",[dict(path=p.name,size_bytes=p.stat().st_size,sha256=digest(p))
            for p in sorted(root.iterdir()) if p.is_file() and p.name!="file_manifest.csv"])
    else:
        build(*(Path(s).expanduser() for s in sys.argv[1:]))
