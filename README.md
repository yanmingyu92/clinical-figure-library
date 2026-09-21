# Clinical Figure Library

### Reproducible clinical trial visualizations in R and Python

**By Jaime Yan · Personal noncommercial use only · Attribution and citation required**

**[Explore the live demo →](https://jaimeyan.com/lab/figures.html)** · [Clinical Data Lab](https://jaimeyan.com/lab.html) · [Jaime Yan's website](https://jaimeyan.com) · [Figure gallery](#figure-gallery) · [Quick start](#quick-start) · [Methods](SPEC.md) · [Numerical QC](qc.json) · [Cite this work](CITATION.md) · [License](LICENSE)

Six clinical figure templates with independently executed R and Python implementations, editable native plot objects, synthetic teaching inputs and numerical verification. Follow each result from input data to methods, source code and exported figure.

Explore the [live Figure Library](https://jaimeyan.com/lab/figures.html): switch between independently executed R/Python renders, inspect numerical tables and source, and download full example outputs. The [seven CDISC Pilot cases](https://jaimeyan.com/lab.html) use a separate public test dataset. See [demo guide](docs/DEMO.md).

## Figure gallery

These are actual Python execution outputs, not mockups. The independently executed [R gallery](docs/gallery/r) is also included. All examples use fictional data, separate from CDISC Pilot.

| Individual change | Effect and uncertainty |
|---|---|
| [![Waterfall: ranked individual changes](docs/gallery/python/waterfall.png)](https://jaimeyan.com/lab/figures/waterfall.html) | [![Forest: subgroup estimates and confidence intervals](docs/gallery/python/forest.png)](https://jaimeyan.com/lab/figures/forest.html) |
| **[Waterfall demo](https://jaimeyan.com/lab/figures/waterfall.html)** — best observed change and assessment counts; no implied RECIST classification. | **[Forest demo](https://jaimeyan.com/lab/figures/forest.html)** — mean differences and Welch intervals, with each subgroup's complete-pair denominator. |

| Multidomain profile | Participant timeline |
|---|---|
| [![Radar: fixed symptom-domain axes](docs/gallery/python/radar.png)](https://jaimeyan.com/lab/figures/radar.html) | [![Swimmer: follow-up and assessment markers](docs/gallery/python/swimmer.png)](https://jaimeyan.com/lab/figures/swimmer.html) |
| **[Radar demo](https://jaimeyan.com/lab/figures/radar.html)** — fixed 0–100 scales, common direction and separate n per spoke. | **[Swimmer demo](https://jaimeyan.com/lab/figures/swimmer.html)** — observed duration, assessment and ongoing follow-up use distinct marks. |

| Longitudinal change | Laboratory categories |
|---|---|
| [![Spider: individual trajectories with missing visits](docs/gallery/python/spider.png)](https://jaimeyan.com/lab/figures/spider.html) | [![Laboratory shift: paired category counts](docs/gallery/python/shift.png)](https://jaimeyan.com/lab/figures/shift.html) |
| **[Spider demo](https://jaimeyan.com/lab/figures/spider.html)** — individual trajectories with gaps; no interpolation. | **[Shift demo](https://jaimeyan.com/lab/figures/shift.html)** — complete nine-cell matrices with paired-arm denominators. |

Every figure is also exported as SVG and PDF when you run the examples. CSV/JSON preserve unrounded values. Sharing figures or tables requires the [Jaime Yan credit and citation](CITATION.md).

## Quick start

```sh
git clone https://github.com/yanmingyu92/clinical-figure-library.git
cd clinical-figure-library
```

Prepare an environment matching [environment.json](environment.json). Tested versions: Python 3.13.13; pandas 3.0.3, NumPy 2.4.6, SciPy 1.17.1, Matplotlib 3.10.9; R 4.6.0; ggplot2 4.0.3, jsonlite 2.0.0. These are recorded versions, not a claim that other versions are incompatible. No command below installs packages or changes a global environment.

```sh
python scripts/generate_data.py
python scripts/render.py
Rscript --vanilla scripts/render.R
Rscript --vanilla scripts/verify.R
python scripts/verify.py
```

Inspect `outputs/python/` and `outputs/r/` for SVG, PNG, PDF, CSV and JSON. `qc.json` records verification; `manifest.json` records source/input hashes. To try one template, run `python examples/waterfall.py` or `Rscript --vanilla examples/waterfall.R`.

If the local R locale environment is unsupported, set `LC_ALL=C` for that process. On Windows, use the full path to `Rscript.exe` if it is not on PATH.

## Reuse the plotting functions

For permitted personal noncommercial work, add `python/` to your Python import path:

```python
from clinical_figures import prepare, draw

# frames contains the three input tables defined in SPEC.md.
summary = prepare("waterfall", frames)
figure = draw("waterfall", summary)
figure.savefig("waterfall.svg")
```

In R:

```r
source("R/clinical_figures.R")
summary <- prepare_figure("waterfall", frames)
figure <- draw_figure("waterfall", summary)
print(figure)
```

The returned Matplotlib Figure / ggplot object remains editable. `prepare` performs the analysis; `draw` renders the summary. Columns, units, validation, populations, missingness and limitations are in [SPEC.md](SPEC.md). The functions do not guess ADaM mappings. This is a source library, not a CRAN/PyPI release.

## Evidence and boundaries

- R and Python independently read raw CSV inputs and compute 248 structured rows; neither imports the other's results.
- 974 observed numerical values agree within absolute/relative tolerance `1e-9`; counts agree exactly. Recorded maximum absolute difference: approximately `4.97e-14`.
- Known-answer fixtures, invalid-input checks, count reconciliation, output hashes and layout checks accompany the analysis. See [qc.json](qc.json) and [validation report](REPORT.md).
- All 36 participants and endpoints are synthetic examples generated with seed `20260921`. No patient records, employer data or private ClinVista code are included.
- Package-risk QC has **not run**; analysis agreement is not package-risk assessment or regulatory validation.
- The website explores precomputed outputs without arbitrary-code execution, patient-data upload or an analysis server.

Existing ggplot2 and Matplotlib engines are reused directly. tern, forestplot and other clinical libraries informed design but are not claimed as installed integrations. See [REFERENCES.md](REFERENCES.md) and [pinned upstream metadata](references.json).

## License and required citation

The **Jaime Yan Personal Noncommercial Attribution License 1.0** permits personal noncommercial use, including self-study, unpaid teaching and independent noncommercial research. **Business use is not permitted**, including use for an employer or client, consulting, commercial trial deliverables and paid products or services, without separate written permission.

Identify **Jaime Yan as the original author**, retain the license and notices, and cite this work when sharing figures, tables, adaptations, reports or publications. Citation does not waive the noncommercial restriction. This is source-available software under a custom license, not an OSI-approved open-source license. Read [LICENSE](LICENSE) for the full terms.

> Yan, Jaime. (2026). *Clinical Figure Library: Reproducible R and Python Clinical Trial Visualizations* (Version 0.1.0) [Computer software]. https://github.com/yanmingyu92/clinical-figure-library

Use [CITATION.cff](CITATION.cff) or [BibTeX and figure-credit examples](CITATION.md). Report the actual version or commit used. Contact Jaime Yan through [jaimeyan.com](https://jaimeyan.com) for permission outside the license.

## Website integration

For a compatible local Astro checkout, `python scripts/publish.py PATH_TO_LOCAL_SITE` copies verified assets, source, license and citation files into that checkout. It validates hashes and performs **no network publication**. Rebuild the Astro site separately. It does not deploy a website or enable GitHub Pages.
