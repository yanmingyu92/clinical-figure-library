# Copyright (c) 2026 Jaime Yan. Personal noncommercial use only.
# Attribution and citation required; see LICENSE and CITATION.cff.
"""Record public upstream metadata; never install, execute or vendor remote code."""
import json
import urllib.request
from datetime import datetime, timezone
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
repos=["pharmaverse/tern","LSYS/forestplot","Merck/forestly","openpharma/visR","tgerke/ggswimlane","matplotlib/matplotlib","tidyverse/ggplot2"]
def get(url):
    with urllib.request.urlopen(urllib.request.Request(url,headers={"User-Agent":"ClinicalFigureLibrary-local-reference-audit"}),timeout=30) as r:return json.load(r)
rows=[]
for repo in repos:
    meta=get(f"https://api.github.com/repos/{repo}")
    commit=get(f"https://api.github.com/repos/{repo}/commits/{meta['default_branch']}")
    rows.append(dict(repository=repo,url=meta["html_url"],commit=commit["sha"],commit_date=commit["commit"]["committer"]["date"],
        archived=meta["archived"],license=(meta.get("license") or {}).get("spdx_id","unknown"),
        license_url=f"https://github.com/{repo}/tree/{commit['sha']}",retrieved_utc=datetime.now(timezone.utc).isoformat()))
    print(repo,rows[-1]["license"],rows[-1]["commit"][:12])
(ROOT/"references.json").write_text(json.dumps(rows,indent=2),encoding="utf-8")
