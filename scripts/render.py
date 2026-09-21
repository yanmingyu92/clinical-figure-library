# Copyright (c) 2026 Jaime Yan. Personal noncommercial use only.
# Attribution and citation required; see LICENSE and CITATION.cff.
"""Execute all Python examples and export the independently computed tables."""
from pathlib import Path
import sys
import json
import platform
import importlib.metadata
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"python"))
from clinical_figures import prepare, draw, KINDS
import pandas as pd
import matplotlib.pyplot as plt

out=ROOT/"outputs"/"python";out.mkdir(parents=True,exist_ok=True)
frames={name:pd.read_csv(ROOT/"data"/f"{name}.csv") for name in ["subjects","tumor","domains"]}
for kind in KINDS:
    summary=prepare(kind,frames)
    summary.to_csv(out/f"{kind}.csv",index=False,float_format="%.16g")
    summary.to_json(out/f"{kind}.json",orient="records",double_precision=15,indent=2)
    fig=draw(kind,summary)
    for ext in ["svg","png","pdf"]:fig.savefig(out/f"{kind}.{ext}",dpi=160)
    plt.close(fig)
    print(f"PASS Python {kind}: {len(summary)} computed rows; SVG PNG PDF")
(out/"environment.json").write_text(json.dumps({"python":platform.python_version(),"packages":{n:importlib.metadata.version(n) for n in ["pandas","numpy","scipy","matplotlib"]}},indent=2),encoding="utf-8")
