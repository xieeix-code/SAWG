# Third-Party Notices

The MIT License in `LICENSE` applies **only** to original source files, summary tables derived from our experiments, and documentation authored by Yuhang Xie in this repository. It does **not** grant rights to any third-party algorithms, benchmark source code, benchmark input datasets, or commercial MATLAB toolboxes.

## Redistribution Summary

**No third-party source code, compiled MEX binaries, or third-party benchmark datasets are redistributed in this repository.** All local paths intended for user-supplied third-party materials (`algorithms/baselines/external/`, `benchmarks/CEC*/input_data/`, `benchmarks/CEC*/cec*_func.cpp`, `benchmarks/CEC*/license.txt`, and `*.mex*`) are excluded via `.gitignore`.

## 1. Initialization Function Provenance

- `algorithms/initialization.m` is an independent clean-room implementation of uniform box initialization written specifically for this public release.
- Earlier internal research scripts used a third-party `initialization.m` copy; that third-party file is **not** redistributed here.

## 2. Baseline Metaheuristic Algorithms (Not Redistributed)

The 9 baseline algorithms compared in the article (`GWO`, `TOC`, `PSO`, `HHO`, `PGA`, `RIME`, `SAO`, `SOO`, `WOA`) are **not** included because archived local copies lacked verified upstream open-source license headers (and several contained stripped headers or third-party promotional comments).

Users wishing to run multi-algorithm comparisons should obtain each implementation from its respective upstream source and place it locally in `algorithms/baselines/external/`; see `algorithms/baselines/README.md` for citations, interface contracts, and validation helpers.

## 3. IEEE CEC 2017 / 2020 Benchmarks (Not Redistributed)

- Official benchmark definitions, C/C++ evaluators (`cec17_func.cpp`, `cec20_func.cpp`), and 493 `input_data/*.txt` matrices originate from the IEEE CEC benchmark committees led by P. N. Suganthan et al.:
  - CEC2017: `https://github.com/P-N-Suganthan/CEC2017-BoundContrained`
  - CEC2020: `https://github.com/P-N-Suganthan/2020-Bound-Constrained-Opt-Benchmark`
- Local archived copies contained third-party MATLAB File Exchange repackaging `license.txt` templates whose upstream coverage was not verified; therefore, neither `cec*_func.cpp`, compiled MEX binaries, nor the 493 `input_data/*.txt` files are redistributed here.
- This repository distributes only our own MATLAB dimension wrappers (`CEC17_D*.m`, `CEC20_D*.m`), build/validation helpers, SHA-256 input manifest (`benchmarks/cec_input_manifest.csv`), and fixed-input numerical reference values (`benchmarks/cec_reference_values.csv`). See `benchmarks/CEC_SETUP.md` for local setup and compilation steps.

## 4. Commercial Runtime Dependencies (MathWorks, Inc.)

- **MATLAB** and **Statistics and Machine Learning Toolbox**: required by `random('Normal', ...)` inside the local `levy` helper (`algorithms/SAWG.m`), `tiedrank` and `friedman` in `experiments/statistics/run_friedman_analysis.m`, and statistical visualization helpers in `analysis/`.
- **Deep Learning Toolbox** (optional): required only if running an unmodified external `RIME.m` that calls `normr()`.

All MathWorks products are proprietary commercial software governed by MathWorks licensing terms and are not distributed here.
