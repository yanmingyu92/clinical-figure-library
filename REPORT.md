# Local validation report

Publication update: the owner subsequently authorized preparing a public GitHub repository and selected the Jaime Yan Personal Noncommercial Attribution License 1.0. The implementation and validation record below documents the earlier local acceptance. The current LICENSE and CITATION files supersede the original reserved-rights draft. The website was subsequently deployed and production-checked on 2026-09-21; see [live demo guide](docs/DEMO.md). Website deployment is separate from repository publication. The earlier local results below are historical; this release reran 122 Python checks, 10 R fixtures and 974 numerical comparisons successfully.

Date: 2026-09-21. Scope: local repository and local Clinical Data Lab integration only. No remote repository, service registration, push or deployment was performed.

## Delivered

Six reusable templates in both R and Python: waterfall, forest, radar, swimmer, spider and laboratory shift. Each implementation returns an editable plot object and independently computes its own structured result table. Both languages produced SVG, PNG and PDF files from the fictional input data. The 36 fictional participants are unrelated to the CDISC Pilot cases.

The library has explicit input validation, statistical contracts, missingness rules, fixed treatment colors and numerical export. The local website provides a gallery, six directly addressable pages, language switching, source copying/downloading, result expansion, full-size vector viewing, searchable/sortable/paged accessible tables, methods and QC. Search affects table rows only; all figure and CSV downloads contain the full example population. No browser analysis engine is claimed.

## Executed evidence

- 248 structured rows and 974 observed numerical values compared between independent R and Python calculations. Maximum absolute difference: `4.973799150320701e-14`; absolute and relative tolerance `1e-9`; count columns agree exactly.
- 122 Python comparison, fixture, invariant, artifact and layout checks; 10 independent R fixture/invariant checks. Both minimal waterfall examples were executed.
- Edge 153.0.4234.48: 161 figure UI assertions, plus 10 cold-load/network/error/fallback assertions.
- Chrome 150.0.7871.101: 54 responsive assertions across six templates at 390, 768 and 1440 px.
- 48 actual browser export downloads parsed and byte-hash matched to execution artifacts. Source ZIP checked against its manifest. The local artifact checker passed 129 checks including seven page/canonical/link checks.
- Existing Lab regression: 503 assertions. Existing website regression: 55 assertions. Existing converter/mock/video regression: 9 assertions. Existing result downloads: 262 CSV rows, 21 SVGs and two exact source downloads checked.
- All six requested repository commands passed before the extension and after integration: `tools:check`, `mockgen:check`, `tools:release:check`, `build`, `qc:blog`, and `node scripts/blog-qc.mjs --all`.
- Build expanded from 182 to 189 generated pages. Local link audit inspected 190 HTML pages including 404, with no missing local link targets. There are 16 Lab pages including the new gallery and six templates.

Browser measurements were collected on loopback with a fresh context and no throttling; they are local observations, not public-site performance scores. The tests blocked all external requests: no external requests or non-GET submissions were observed. This is an Edge/Chrome check, not a Safari/Firefox or comprehensive accessibility certification.

## Visual corrections made during review

Removed the R radar's duplicate legend and background grid; separated forest estimate text from the zero line; moved Python swimmer/waterfall/spider legends outside the data region; kept matrix arm order consistent; embedded Python SVG glyph outlines to prevent Windows font fallback. Contact sheets of all 12 renders and desktop/mobile browser screenshots were inspected. Source copying normalizes Windows clipboard CRLF for comparison; the downloaded source bytes are checked exactly.

The existing artifact check initially assumed exactly nine Lab pages. It was updated to assert the explicit set of all 16 expected paths, retaining link and duplicate-route checks. No statistical or release check was disabled.

## Reuse, environment and boundaries

See `REFERENCES.md` and pinned upstream metadata in `references.json`. The installed ggplot2 and Matplotlib engines are reused directly. Other libraries informed design decisions but were not installed, invoked or presented as integrations. No study-specific ClinVista source, data or private report is redistributed. No new dependencies were installed. Actual versions are in `environment.json`; source/input SHA-256 values are in `manifest.json`, output hashes and execution time in `qc.json`.

The initial R locale warnings were avoided for final runs using the process-local `LC_ALL=C`. Final rendering logs have no plotting warnings. Python and R figures are visually comparable, not pixel-identical: native renderer typography, polar grid shape and markers can differ while numerical contracts agree.

## Remaining limits

This is a source library, not a packaged CRAN/PyPI release. API validation currently follows the explicit bundled data contract rather than arbitrary ADaM mapping. Mobile users can use the numerical table or open the full-size vector to read dense labels. Synthetic tumor diameters do not establish RECIST response, and subgroup results are exploratory teaching examples.

The existing user package-QC tool has not been uniquely identified, so package-risk assessment is **not run**. Numerical agreement and presentation checks do not substitute for package-risk review or regulatory validation. The current original-code license permits personal noncommercial use with mandatory Jaime Yan attribution and citation; business use requires separate written permission. No 'state of the art' superiority claim was made without a comparative benchmark.

Raw execution logs and screenshots are local evidence under the repository's ignored `evidence/` directory and the website's `tools/clinical-data-lab/evidence/`, never under the public website assets.
