"""Run from the repository root using Python with the pinned FIT dependency."""
import csv
import hashlib
import math
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path


PACKAGES = {
    "garmin-fit-strava-provenance-v1-15562928333-2026-11-23": 21,
    "gps-fit-archive-reconnaissance-v1-2026-11-23": 6,
    "gps-fit-cross-activity-provenance-v1-2026-11-24": 26,
    "gps-fit-three-way-measurement-v1-2026-11-25": 41,
}
EXPECTED_IDS = ["15562928333", "31690375", "1128729284", "44605096"]
FOCUSES = dict(zip(("kingston", "cannon_street", "underground_car_park", "ordinary_control"),
                   ("kingston_reacquisition", "cannon_displacement", "car_park", "ordinary_discrepancy")))


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def rows(path):
    with path.open(newline="") as stream:
        return list(csv.DictReader(stream))


def require(condition, message):
    if not condition:
        raise ValueError(message)


def verify_measurements(previous, output):
    fields = {"seconds": "elapsed_time_difference_seconds", "geographic": "geographic_displacement_metres",
              "reported": "device_distance_difference_metres",
              "signed": "gps_device_distance_signed_difference_metres"}
    check_rows = []
    for case, focus in FOCUSES.items():
        current = rows(output / f"{case}_focus.csv")
        prior = rows(previous / f"{focus}_intervals.csv")
        require(len(current) == len(prior) and len(current) > 0, focus)
        for a, b in zip(current, prior):
            require((a["from"], a["to"]) == (b["from_sample_index"], b["to_sample_index"]), focus)
            for field, old in fields.items():
                x, y = a[field], b[old]
                require((not x and not y) or (x and y and math.isclose(float(x), float(y), abs_tol=1e-9)), focus)
        check_rows.append((case, len(current), "PASS"))
    with (output / "measurement_reproduction.csv").open("x", newline="") as stream:
        writer = csv.writer(stream)
        writer.writerow(("case", "matched_pairs", "status"))
        writer.writerows(check_rows)


def build(audits, output):
    require(not output.exists(), f"Destination already exists: {output}")
    for name, count in PACKAGES.items():
        root = audits / name
        manifest = rows(root / "file_manifest.csv")
        require(len({r["path"] for r in manifest}) == len(manifest) == count, name)
        for r in manifest:
            p = root / r["path"]
            require(p.stat().st_size == int(r["size_bytes"]) and digest(p) == r["sha256"], str(p))
        print(f"{name}: {count}/{count}", flush=True)
    inventory = audits / list(PACKAGES)[-1] / "source_inventory.csv"
    sources = rows(inventory)
    require([r["activity_id"] for r in sources] == EXPECTED_IDS, "Unexpected activity population")
    for r in sources:
        source = Path(r["fit_path"])
        require(digest(source) == r["fit_sha256"] and source.stat().st_size == int(r["fit_size_bytes"]), str(source))
    scripts = Path("scripts/audits")
    output.mkdir()
    with tempfile.TemporaryDirectory(prefix="cumulative-fit-") as work:
        for r in sources:
            subprocess.run([sys.executable, str(scripts / "decode_fit_three_way_measurement.py"),
                            r["fit_path"], str(Path(work) / r["activity_id"])], check=True)
        subprocess.run(["Rscript", "--vanilla", str(scripts / "characterise_fit_cumulative_disagreement.R"),
                        work, str(output), str(inventory)], check=True)
    for name in ("build_fit_cumulative_disagreement.py", "characterise_fit_cumulative_disagreement.R",
                 "decode_fit_three_way_measurement.py", "requirements-fit-provenance.txt"):
        shutil.copyfile(scripts / name, output / name)
    shutil.copyfile(inventory, output / "source_inventory.csv")
    shutil.copyfile("R/quality/gps_measurement_foundation.R", output / "gps_measurement_foundation.R")
    shutil.copyfile("tests/testthat/test-fit-cumulative-disagreement.R",
                    output / "test-fit-cumulative-disagreement.R")
    verify_measurements(inventory.parent, output)


def manifest(output):
    files = sorted(p for p in output.iterdir() if p.is_file() and p.name != "file_manifest.csv")
    with (output / "file_manifest.csv").open("x", newline="") as stream:
        writer = csv.writer(stream)
        writer.writerow(["path", "size_bytes", "sha256"])
        writer.writerows((p.name, p.stat().st_size, digest(p)) for p in files)


if __name__ == "__main__":
    if len(sys.argv) == 3 and sys.argv[1] == "--manifest":
        manifest(Path(sys.argv[2]))
    elif len(sys.argv) == 3:
        build(*(Path(arg).expanduser() for arg in sys.argv[1:]))
    else:
        sys.exit("Usage: build_fit_cumulative_disagreement.py AUDITS OUTPUT | --manifest OUTPUT")
