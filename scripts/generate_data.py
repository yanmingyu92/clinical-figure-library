# Copyright (c) 2026 Jaime Yan. Personal noncommercial use only.
# Attribution and citation required; see LICENSE and CITATION.cff.
"""Generate fictional teaching inputs; never read clinical or employer data."""
from pathlib import Path
import csv
import random

ROOT = Path(__file__).resolve().parents[1]
SEED = 20260921

def main():
    rng = random.Random(SEED)
    subjects, tumor, domains = [], [], []
    for i in range(36):
        sid = f"S{i+1:02d}"
        arm = "Reference" if i < 18 else "Investigational"
        active = i >= 18
        followup = 13 + (i * 7 % 15)
        base = round(rng.uniform(30, 110), 3)
        best = rng.uniform(-65, 45) - (12 if active else 0)
        subjects.append(dict(subject=sid, arm=arm, sex="F" if i % 2 else "M",
            age=48 + (i * 7 % 34), followup=followup, ongoing=int(i % 3 != 0),
            milestone=4 + (i * 3 % 8), alt_baseline=round(rng.uniform(.25, 1.55), 4),
            alt_week12="" if i in (7, 28) else round(rng.uniform(.25, 2.2), 4)))
        for week in (0, 4, 8, 12):
            value = base if week == 0 else round(base * (1 + (best * week / 12 + rng.uniform(-8, 8)) / 100), 4)
            if week and (i == 35 or (i % 8 == 0 and week == 8)):
                value = ""
            tumor.append(dict(subject=sid, week=week, diameter=value))
        for j, domain in enumerate(("Fatigue", "Pain", "Sleep", "Appetite", "Mobility")):
            b = round(rng.uniform(40, 80), 4)
            change = rng.uniform(-14, 5) - (7 + j * 2 if active else 0)
            domains.extend([dict(subject=sid, domain=domain, week=0, score=b),
                dict(subject=sid, domain=domain, week=12,
                     score="" if (i + j * 3) % 19 == 0 else round(max(0, b + change), 4))])
    out = ROOT / "data"
    out.mkdir(exist_ok=True)
    for name, rows in [("subjects", subjects), ("tumor", tumor), ("domains", domains)]:
        with (out / f"{name}.csv").open("w", newline="", encoding="utf-8") as f:
            writer = csv.DictWriter(f, fieldnames=rows[0]); writer.writeheader(); writer.writerows(rows)
    print(f"Generated 36 fictional subjects; seed={SEED}")

if __name__ == "__main__":
    main()
