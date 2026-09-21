# Copyright (c) 2026 Jaime Yan. Personal noncommercial use only.
# Attribution and citation required; see LICENSE and CITATION.cff.
"""Run from repository root: python examples/waterfall.py."""
from pathlib import Path
import sys
import pandas as pd
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"python"))
from clinical_figures import prepare, draw
frames={k:pd.read_csv(ROOT/"data"/f"{k}.csv") for k in ["subjects","tumor","domains"]}
result=prepare("waterfall",frames)
fig=draw("waterfall",result)
(ROOT/"outputs").mkdir(exist_ok=True)
fig.savefig(ROOT/"outputs"/"example-waterfall-python.svg")
