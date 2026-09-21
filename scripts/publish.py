# Copyright (c) 2026 Jaime Yan. Personal noncommercial use only.
# Attribution and citation required; see LICENSE and CITATION.cff.
"""Copy audited outputs to a local Astro tree, never to a network destination."""
from pathlib import Path
import sys,shutil,json,hashlib,zipfile
ROOT=Path(__file__).resolve().parents[1]
site=Path(sys.argv[1]).resolve()
assert (site/"astro.config.mjs").is_file(),"Expected local Astro workspace"
qc=json.loads((ROOT/"qc.json").read_text());manifest=json.loads((ROOT/"manifest.json").read_text())
assert qc["status"]=="pass"
for name,digest in manifest["files"].items():
    assert hashlib.sha256((ROOT/name).read_bytes()).hexdigest()==digest,f"Source changed since QC: {name}"
for name,digest in qc["artifacts"].items():
    assert hashlib.sha256((ROOT/"outputs"/name).read_bytes()).hexdigest()==digest,f"Artifact changed since QC: {name}"
out=site/"public/figure-library";out.mkdir(parents=True,exist_ok=True)
for lang in ["r","python"]:
    (out/lang).mkdir(exist_ok=True)
    for kind in ["waterfall","forest","radar","swimmer","spider","shift"]:
        for ext in ["svg","png","pdf","csv","json"]:shutil.copy2(ROOT/"outputs"/lang/f"{kind}.{ext}",out/lang)
for folder in ["R","python","data","scripts","examples"]:
    for p in (ROOT/folder).glob("*"):
        if p.is_file():
            dest=out/"source"/folder/p.name;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,dest)
for name in ["README.md","SPEC.md","LICENSE","NOTICE","CITATION.cff","CITATION.md","REFERENCES.md","REPORT.md","references.json","manifest.json","environment.json","qc.json"]:
    shutil.copy2(ROOT/name,out/name)
with zipfile.ZipFile(out/"clinical-figure-library-source.zip","w",zipfile.ZIP_DEFLATED) as z:
    for name in ["README.md","SPEC.md","LICENSE","NOTICE","CITATION.cff","CITATION.md","REFERENCES.md","REPORT.md","references.json","manifest.json","environment.json","qc.json"]:z.write(ROOT/name,name)
    for name in manifest["files"]:
        if name not in z.namelist():z.write(ROOT/name,name)
    for p in (ROOT/"docs").rglob("*"):
        if p.is_file() and p.relative_to(ROOT).as_posix() not in z.namelist():z.write(p,p.relative_to(ROOT).as_posix())
print("Copied verified figure assets and executable source bundle into local website")
