"""Build a read-only G3B.3D1 evidence index from accepted calibration packages."""
import csv
import hashlib
import math
import shutil
import sys
from collections import Counter
from pathlib import Path

B = "gps-independent-diagnostics-g3b3b-v1-2026-11-22"
C = "gps-local-cumulative-disagreement-g3b3c2-v1-2026-11-26"
P = "garmin-fit-strava-provenance-v1-15562928333-2026-11-23"
STAGE = "gps-qualification-stage2c-evidence-new"
SUP = "gps-qualification-stage2ca-supplementary-office-onset-31856627-2026-11-20"
REVIEW = "gps-qualification-stage2ca-scientific-reconciliation-v2-2026-11-20"
MANUAL = "gps-reference-window-results/manual_label_reviewed_2026-11-06.csv"


def rows(path):
    with path.open(newline="") as stream:
        return list(csv.DictReader(stream))


def write(path, records, fields=None):
    with path.open("x", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=list(records[0]) if fields is None else fields)
        writer.writeheader()
        writer.writerows(records)


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def require(ok, message):
    if not ok:
        raise ValueError(message)


def source_support(row, observations):
    """Resolve native measurement support, not inferred responsibility."""
    key = row["diagnostic_name"]
    indexes = [int(o["sample_index"]) for o in observations]
    lookup = {value: j for j, value in enumerate(indexes)}
    f, t = row["from_sample_index"], row["to_sample_index"]
    if row["grain"] == "SEGMENT":
        a, b = lookup[int(f)], lookup[int(t)]
        require(b == a + 1, "Pair is not consecutive within request")
        if key == "implied_movement_plausibility" and a > 0:
            return ("TRIPLET" if "speed_change_mps=NA" not in row["measured_characteristics"]
                    else "PAIR_WITH_PRIOR_CONTEXT"), indexes[a-1:b+1], [int(f), int(t)]
        return "PAIR", indexes[a:b+1], [int(f), int(t)]
    f, t = row["sequence_start_sample_index"], row["sequence_end_sample_index"]
    if not f or not t:
        return "REQUEST_WINDOW", indexes, []
    a, b = lookup[int(f)], lookup[int(t)]
    if key == "paired_directional_sequence":
        require(b == a + 3, "Directional sequence must use three pairs")
        return "THREE_PAIR_WINDOW", indexes[a:b+1], indexes[a:b+1]
    if row["grain"] == "ACTIVITY":
        return "REQUEST_WINDOW", indexes[a:b+1], []
    return "RUN_WITH_FOLLOWING_CONTEXT" if b+1 < len(indexes) else "RUN", indexes[a:b+2], indexes[a:b+1]


def relation(a, b):
    if not a or not b:
        return "NO_TARGET"
    a, b = set(a), set(b)
    if a == b:
        return "EXACT"
    if a < b:
        return "CONTAINED"
    if a & b:
        return "PARTIAL"
    return "DISJOINT"


def window_anchor(record, observations):
    """Confirm endpoint identity and values on existing Strava correspondence."""
    ids = range(int(record["from"]), int(record["to"])+1)
    return all(i in observations for i in ids)


def availability(row):
    if row["applicability"] in ("IMPLIED_SPEED_UNDEFINED", "DISTANCE_COMPARISON_UNAVAILABLE",
                               "RUN_WITH_INCOMPLETE_TIME_OR_DISTANCE"):
        return "UNAVAILABLE_REQUIRED_MEASUREMENT"
    if row["evidence_state"] == "UNINFORMATIVE":
        return "UNINFORMATIVE_NATIVE_REASON"
    if row["evidence_state"] == "LEGITIMATE_BEHAVIOUR_CONSISTENT":
        return "ORDINARY_OR_LEGITIMATE_AT_RESEARCH_SETTINGS"
    return "INTERPRETABLE_NOT_ATTRIBUTED"


def build(audits, out):
    inventory = {}

    def tracked(path, expected=None):
        value = digest(path)
        if expected:
            require(value == expected, f"Hash mismatch: {path}")
        inventory[str(path.relative_to(audits))] = value
        return rows(path)

    manifests = {}
    manual_hash = None
    for package in (B, C, P, STAGE, SUP, REVIEW):
        root = audits/package
        index = {}
        for item in tracked(root/"file_manifest.csv"):
            name = item.get("file_name") or item["path"]
            path = Path(name)
            if not path.is_absolute():
                path = root/path
            if package == REVIEW and str(path).endswith("/"+MANUAL):
                manual_hash = item["sha256"]
            if path.is_relative_to(root):
                index[path] = item["sha256"]
        manifests[package] = index

    def accepted(package, name):
        path = audits/package/name
        return tracked(path, manifests[package][path])

    for r in accepted(B, "input_manifest.csv"):
        path = Path(r["manifest_path"])
        require(path.parent.name in (STAGE, SUP, REVIEW), "Unexpected upstream package")
        require(digest(audits/path.parent.name/path.name) == r["manifest_sha256"],
                "Accepted G3B.3B upstream manifest mismatch")
    findings = accepted(B, "diagnostic_findings.csv")
    contexts = accepted(REVIEW, "contextual_findings.csv")
    boundaries = accepted(REVIEW, "disturbance_boundary_recovery_register.csv")
    decisions = accepted(REVIEW, "scientific_decision_reconciliation.csv")
    require(manual_hash is not None, "Manual review snapshot must be pinned")
    manual = tracked(audits/MANUAL,manual_hash)
    reviews = []
    for table, items in (("contextual_findings", contexts), ("disturbance_boundary_recovery_register", boundaries),
                         ("scientific_decision_reconciliation", decisions)):
        for row, item in enumerate(items, 2):
            start = item.get("sample_index") or item["from_sample_index"]
            end = item.get("sample_index") or item["to_sample_index"]
            if start and end:
                reviews.append(dict(review_id=f"{table}:{row}", activity_id=item["activity_id"],
                    start=start, end=end, entity=item.get("entity_type", "CONTEXT"),
                    status=item["governance_status"], detail=item.get("owner_confirmed_finding")
                    or item.get("owner_assessment") or item["current_research_label"]))
    for j,item in enumerate(manual,2):
        if item["activity_id"]!="15562928333" or item["case_key"]!="READING_LARGEST_DISPLACEMENT":
            continue
        start = item.get("sample_index") or item["from_sample_index"]
        end = item.get("sample_index") or item["to_sample_index"]
        reviews.append(dict(review_id=f"manual_label_reviewed_2026-11-06:{j}",
            activity_id=item["activity_id"],start=start,end=end,entity=item["entity_type"],
            status="EXISTING_CALIBRATION_SNAPSHOT",detail=item["manual_label"]))
    observations = {}
    for row in findings:
        request = row["request_id"]
        if request not in observations:
            package = SUP if request.startswith("STAGE2CA_") else STAGE
            observations[request] = accepted(package, f"{request}/reference_window_observations.csv")
            indices = [int(o["sample_index"]) for o in observations[request]]
            require(indices == sorted(set(indices)), f"Invalid observation order: {request}")

    # C.2 measurements retain their original FIT or downstream namespace.
    local = accepted(C, "rows.csv")
    clock_coverage = accepted(C, "window_coverage.csv")
    focused = accepted(C, "fs.csv")
    provenance = accepted(P, "kingston_segment_comparison.csv")
    request = "STAGE2C_EPISODE_15562928333_KINGSTON_REACQUISITION"
    obs = {int(o["sample_index"]): o for o in observations[request]}
    bridge = {(r["from_sample_index"],r["to_sample_index"]):r for r in provenance
              if r["representation"] == "STRAVA_RAW_AND_SILVER"}
    checked_pairs = {}
    for j,r in enumerate(focused,2):
        if r["case"] != "strava_kingston":
            continue
        ids = (r["from"],r["to"])
        source = bridge[ids]
        require(window_anchor(r,obs), "Downstream support absent")
        a,b = [obs[int(i)] for i in ids]
        checks = [(a["latitude"],source["from_latitude"]),(a["longitude"],source["from_longitude"]),
                  (b["latitude"],source["to_latitude"]),(b["longitude"],source["to_longitude"]),
                  (float(b["time_seconds"])-float(a["time_seconds"]),r["seconds"]),
                  (float(b["distance_metres"])-float(a["distance_metres"]),r["reported"]),
                  (r["geographic"],source["geographic_displacement_metres"]),
                  (r["signed"],source["gps_device_distance_signed_difference_metres"])]
        require(all(math.isclose(float(x),float(y),rel_tol=0,abs_tol=1e-8) for x,y in checks),
                f"Downstream source mismatch: {ids}")
        checked_pairs[tuple(map(int,ids))] = f"C2_FOCUS:{j}"
    require(len(checked_pairs)==13, "Unexpected downstream focus count")
    window_rows = []
    for j,r in enumerate(local,2):
        if r["kind"] in ("sequence","pairs","seconds"):
            continue
        window_rows.append(dict(window_id=f"C2:{j}",representation="STRAVA_RAW_AND_SILVER"
            if r["case"]=="strava_kingston" else "ORIGINAL_FIT",**r))
    matrix, links, pair_links, review_links = [], [], [], []
    by_activity = {}
    for review in reviews:
        by_activity.setdefault(review["activity_id"], []).append(review)
    for j,r in enumerate(findings,2):
        key = f"B:{j}"
        grain, support, target = source_support(r,observations[r["request_id"]])
        indexed = {int(o["sample_index"]):o for o in observations[r["request_id"]]}
        elapsed = [indexed[i]["time_seconds"] for i in support]
        span = float(elapsed[-1])-float(elapsed[0]) if all(x not in ("","NA") for x in elapsed) else ""
        matrix.append(dict(evidence_id=key,native_support_grain=grain,support_ids=" ".join(map(str,support)),
            support_observation_count=len(support),support_elapsed_span_seconds=span,
            association_scope_ids=" ".join(map(str,target)),attribution="NOT_INFERRED",
            availability=availability(r),representation="PLATFORM_SILVER_CALIBRATION",**r))
        for review in by_activity.get(r["activity_id"],[]):
            ids = list(range(int(review["start"]),int(review["end"])+1))
            overlap = relation(target,ids)
            if overlap not in ("DISJOINT","NO_TARGET"):
                review_links.append(dict(evidence_id=key,review_id=review["review_id"],
                    sample_overlap=overlap,review_entity=review["entity"],interpretation="ASSOCIATION_ONLY"))
        if r["request_id"]!=request:
            continue
        if tuple(target) in checked_pairs:
            overlap = relation(support,target)
            pair_links.append(dict(evidence_id=key,pair_id=checked_pairs[tuple(target)],
                 support_relation=overlap,comparison="EXACT_PAIR_SHARED_INPUTS" if overlap=="EXACT"
                 else "PAIR_TARGET_WITH_EXTRA_CONTEXT"))
        for w in window_rows:
            if w["representation"]!="STRAVA_RAW_AND_SILVER":
                continue
            ids = list(range(int(w["from"]),int(w["to"])+1))
            require(all(pair in checked_pairs for pair in zip(ids,ids[1:])), "Unverified window support")
            overlap = relation(support,ids)
            if overlap not in ("DISJOINT","NO_TARGET"):
                links.append(dict(evidence_id=key,window_id=w["window_id"],support_relation=overlap,
                     comparison="NESTED_CONTEXT_NOT_INDEPENDENT" if overlap in ("EXACT","CONTAINED")
                     else "PARTIAL_OVERLAP_NOT_COMMON_SUPPORT"))
    counts = Counter((r["request_id"],r["diagnostic_family"],r["availability"]) for r in matrix)
    out.mkdir()
    write(out/"diagnostic_matrix.csv",matrix)
    write(out/"local_windows.csv",window_rows)
    write(out/"focused_pairs.csv",[dict(pair_id=f"C2_FOCUS:{j}",**r) for j,r in enumerate(focused,2)])
    write(out/"support_links.csv",links)
    write(out/"pair_links.csv",pair_links)
    write(out/"window_coverage.csv",clock_coverage)
    write(out/"review_index.csv",reviews)
    write(out/"review_associations.csv",review_links)
    write(out/"availability.csv",[dict(request=k[0],family=k[1],availability=k[2],count=v)
                                 for k,v in sorted(counts.items())])
    write(out/"source_hashes.csv",[dict(path=k,sha256=v) for k,v in sorted(inventory.items())])
    shutil.copyfile(__file__,out/Path(__file__).name)
    tests=Path("tests/audits/test_build_gps_comparable_evidence.py")
    shutil.copyfile(tests,out/tests.name)
    print(f"{len(matrix)} findings; {len(links)} support links; {len(review_links)} review associations")


if __name__ == "__main__":
    if len(sys.argv)!=3:
        sys.exit("Usage: build_gps_comparable_evidence.py AUDITS NEW_OUTPUT | --manifest OUTPUT")
    if sys.argv[1]=="--manifest":
        root=Path(sys.argv[2])
        write(root/"file_manifest.csv",[dict(path=p.name,size_bytes=p.stat().st_size,sha256=digest(p))
            for p in sorted(root.iterdir()) if p.is_file() and p.name!="file_manifest.csv"])
    else:
        build(*(Path(s).expanduser() for s in sys.argv[1:]))
