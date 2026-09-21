# Copyright (c) 2026 Jaime Yan. Personal noncommercial use only.
# Attribution and citation required; see LICENSE and CITATION.cff.
"""Compare unrounded independently calculated tables and record artifact hashes."""
from pathlib import Path
import sys, json, hashlib, math, subprocess
from datetime import datetime,timezone
import pandas as pd
import numpy as np
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"python"))
from clinical_figures import KINDS,prepare,validate,welch,draw
import matplotlib.pyplot as plt
from matplotlib.text import Text

def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
    frames={k:pd.read_csv(ROOT/"data"/f"{k}.csv") for k in ["subjects","tumor","domains"]}
    checks=[]
    def check(name,ok):
        assert ok,name
        checks.append({"name":name,"status":"pass"})
    check("Welch known answer",np.allclose(welch([2,4,6],[1,3,5]),[1,-3.533915871055046,5.533915871055046,4],atol=1e-9,rtol=0))
    for name,edit in [
        ("zero baseline",lambda f:f.update(tumor=f["tumor"].assign(diameter=f["tumor"].diameter.mask(f["tumor"].index==0,0)))),
        ("duplicate visit",lambda f:f.__setitem__("tumor",pd.concat([f["tumor"],f["tumor"].iloc[:1]]))),
        ("out-of-range score",lambda f:f.update(domains=f["domains"].assign(score=f["domains"].score.mask(f["domains"].index==0,101)))),
        ("impossible event",lambda f:f.update(subjects=f["subjects"].assign(milestone=100))),
        ("unknown subject",lambda f:f.update(tumor=f["tumor"].assign(subject=f["tumor"].subject.mask(f["tumor"].index==0,"UNKNOWN"))))]:
        bad={k:v.copy() for k,v in frames.items()};edit(bad)
        try:validate(bad)
        except ValueError:check("Reject "+name,True)
        else:raise AssertionError(name)
    comparisons=[];max_delta=0;numeric_count=0
    for kind in KINDS:
        a=pd.read_csv(ROOT/"outputs/python"/f"{kind}.csv");b=pd.read_csv(ROOT/"outputs/r"/f"{kind}.csv")
        check(kind+" columns",list(a.columns)==list(b.columns))
        check(kind+" row count",len(a)==len(b))
        for col in a:
            if pd.api.types.is_numeric_dtype(a[col]):
                check(kind+" "+col,np.allclose(a[col],b[col],atol=1e-9,rtol=1e-9,equal_nan=True))
                valid=a[col].notna()&b[col].notna();delta=float((a.loc[valid,col]-b.loc[valid,col]).abs().max()) if valid.any() else 0
                max_delta=max(max_delta,delta);numeric_count+=int(valid.sum())
                if col in ["n","rank","n_reference","n_investigational","missing","axis_order","visit_n","denominator","row","column","ongoing"]:
                    check(kind+" exact "+col,a[col].equals(b[col]) or (a[col]==b[col]).all())
            else:check(kind+" keys "+col,a[col].equals(b[col]))
        comparisons.append({"figure":kind,"rows":len(a),"status":"pass"})
        for lang in ["python","r"]:
            for ext in ["svg","pdf","png"]:
                p=ROOT/"outputs"/lang/f"{kind}.{ext}";check(f"{lang} {kind} {ext} artifact",p.stat().st_size>500)
    waterfall=prepare("waterfall",frames)
    check("Exclude absent follow-up",len(waterfall)==35 and "S36" not in set(waterfall.subject))
    g=frames["tumor"].loc[frames["tumor"].subject=="S01"]
    expected=100*(g.loc[g.week>0].diameter/g.loc[g.week==0].diameter.iloc[0]-1)
    check("Waterfall independent subject calculation",math.isclose(waterfall.loc[waterfall.subject=="S01","estimate"].iloc[0],expected.min(),abs_tol=1e-12))
    shift=prepare("shift",frames)
    check("Shift counts reconcile",(shift.groupby("arm").n.sum()==17).all())
    check("Shift percentages reconcile",np.allclose(shift.groupby("arm").percent.sum(),100))
    for kind in KINDS:
        fig=draw(kind,prepare(kind,frames));fig.canvas.draw();renderer=fig.canvas.get_renderer()
        clipped=[]
        for text in fig.findobj(Text):
            if not text.get_visible() or not text.get_text():continue
            bounds=text.get_window_extent(renderer)
            if bounds.x0 < -1 or bounds.y0 < -1 or bounds.x1 > fig.bbox.width+1 or bounds.y1 > fig.bbox.height+1:clipped.append(text.get_text())
        check(kind+" export text inside canvas",not clipped)
        if kind in ["swimmer","waterfall","spider"]:
            ax=fig.axes[0];check(kind+" legend does not obscure data",ax.get_legend().get_window_extent(renderer).y0>ax.bbox.y1)
        plt.close(fig)
    rfixtures=json.loads((ROOT/"outputs/r/fixtures.json").read_text())
    check("Executed R fixtures",len(rfixtures)==10 and all(rfixtures.values()))
    tracked=[]
    for folder in ["data","R","python","scripts","examples"]:
        tracked.extend(p for p in (ROOT/folder).rglob("*") if p.is_file() and "__pycache__" not in p.parts)
    tracked.extend(ROOT/name for name in ["LICENSE","NOTICE","CITATION.cff","CITATION.md"])
    manifest={str(p.relative_to(ROOT)).replace("\\","/"):sha(p) for p in sorted(tracked)}
    source_digest=hashlib.sha256(json.dumps(manifest,sort_keys=True).encode()).hexdigest()
    manifest_obj={"seed":20260921,"source_digest":source_digest,"files":manifest}
    (ROOT/"manifest.json").write_text(json.dumps(manifest_obj,indent=2),encoding="utf-8")
    report={"executed_utc":datetime.now(timezone.utc).isoformat(),"status":"pass","source_digest":source_digest,
        "tolerance":{"absolute":1e-9,"relative":1e-9,"counts":"exact"},"figures":comparisons,
        "numeric_values_compared":numeric_count,"maximum_absolute_difference":max_delta,"checks":checks,"r_fixtures":rfixtures,
        "package_quality":{"status":"not-run","reason":"Existing user QC tool identity is unresolved. Numerical verification is not package risk assessment."},
        "data":{"status":"pass","source":"Independent synthetic teaching data; 36 fictional participants; not CDISC Pilot"},
        "artifacts":{f"{lang}/{kind}.{ext}":sha(ROOT/"outputs"/lang/f"{kind}.{ext}") for lang in ["python","r"] for kind in KINDS for ext in ["csv","json","svg","png","pdf"]}}
    (ROOT/"qc.json").write_text(json.dumps(report,indent=2),encoding="utf-8")
    env={lang:json.loads((ROOT/"outputs"/lang/"environment.json").read_text()) for lang in ["python","r"]}
    (ROOT/"environment.json").write_text(json.dumps(env,indent=2),encoding="utf-8")
    print(json.dumps({k:report[k] for k in ["status","numeric_values_compared","maximum_absolute_difference","source_digest"]},indent=2))
    print(f"PASS {len(checks)} checks + {len(rfixtures)} independent R fixtures")

if __name__=="__main__":main()
