"""Research-only input verification, build and separate package sealing."""
import csv
import runpy
import shutil
import subprocess
import sys
from pathlib import Path

prior = runpy.run_path("scripts/audits/build_fit_cumulative_disagreement.py")
C1 = "gps-cumulative-disagreement-g3b3c1-v1-2026-11-26"


def build(audits, out):
    inventory = []
    for name, count in {**prior["PACKAGES"], C1: 39}.items():
        root = audits / name
        manifest = prior["rows"](root / "file_manifest.csv")
        prior["require"](len(manifest) == len({r["path"] for r in manifest}) == count, name)
        for row in manifest:
            path = root / row["path"]
            prior["require"](prior["digest"](path) == row["sha256"]
                             and path.stat().st_size == int(row["size_bytes"]), str(path))
            inventory.append((name, row["path"], row["sha256"]))
        print(name, count, flush=True)
    for row in prior["rows"](audits / C1 / "source_inventory.csv"):
        path = Path(row["fit_path"])
        observed = prior["digest"](path)
        prior["require"](observed == row["fit_sha256"], str(path))
        inventory.append(("FIT", str(path), observed))
    out.mkdir()
    with (out / "source_hashes.csv").open("x", newline="") as stream:
        writer = csv.writer(stream)
        writer.writerow(("package", "path", "sha256"))
        writer.writerows(inventory)
    subprocess.run(["Rscript", "--vanilla", "scripts/audits/local_fit_disagreement.R",
                    str(audits), str(out)], check=True)
    scripts = ("scripts/audits/build_local_fit_disagreement.py",
               "scripts/audits/build_fit_cumulative_disagreement.py",
               "scripts/audits/local_fit_disagreement.R",
               "tests/testthat/test-local-fit-disagreement.R")
    for name in scripts:
        shutil.copyfile(name, out / Path(name).name)


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit("Usage: build_local_fit_disagreement.py AUDITS NEW_OUTPUT | --manifest OUTPUT")
    if sys.argv[1] == "--manifest":
        prior["manifest"](Path(sys.argv[2]))
    else:
        build(*(Path(s).expanduser() for s in sys.argv[1:]))
