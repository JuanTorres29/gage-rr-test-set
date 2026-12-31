"""Writes expected.json from expected.csv, for test suites that would rather read JSON."""

import csv
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
NUMBERS = ("variance", "contribution_pct", "std_dev", "study_variation", "study_variation_pct")

files: dict[str, dict] = {}
with (HERE / "expected.csv").open(encoding="utf-8", newline="") as f:
    for row in csv.DictReader(f):
        one = files.setdefault(row["file"], {
            "interaction_p": float(row["interaction_p"]),
            "interaction": row["interaction"],
            "distinct_categories": int(row["distinct_categories"]),
            "components": {},
        })
        one["components"][row["source"]] = {k: float(row[k]) for k in NUMBERS}

(HERE / "expected.json").write_text(json.dumps(files, indent=2) + "\n", encoding="utf-8", newline="\n")
