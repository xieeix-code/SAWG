# SAWG

[English](README.md) | [简体中文](README_CN.md)

Official MATLAB implementation and reproducibility package for **SAWG (Self-Adaptive AdamW-Guided Optimization)** accompanying the *Entropy* article:

> Yuhang Xie, Wei Li, Cheng Zhong, Shang Gao, Kai Xu, Juanjuan Tu, and Bin Qin, "Self-Adaptive AdamW-Guided Optimization: A Learning-Driven Metaheuristic for Solving Complex Real-World Engineering Problems," *Entropy*, vol. 28, no. 6, art. 660, 2026. DOI: [10.3390/e28060660](https://doi.org/10.3390/e28060660)

## Poster

<img src="SAWG.png" style="zoom:100%;" alt="SAWG.png" />

## Overview

SAWG embeds gradient-learning dynamics from the AdamW optimizer into a derivative-free swarm framework for continuous and constrained black-box optimization:

- **Population-based pseudo-gradient guidance**: combines the population mean direction and elite-guided direction via an iteration- and rank-weighted schedule, normalized into a directional pseudo-gradient signal.
- **AdamW-style adaptive moment update with cosine annealing**: maintains per-individual first- and second-order moments $(m, v)$ with decoupled weight decay and dynamic cosine-annealed learning-rate/weight-decay schedules, embedded in a recursive line-state interaction step.
- **Sigmoid-scheduled Lévy compensation and stagnation-aware OBL restart**: applies Mantegna Lévy jumps around the elite solution and triggers opposition-based learning (OBL) restarts with moment resets on the worst-ranked individuals whenever relative improvement stalls.

## Main Experimental Results

### Main Figures

<table>
  <tr>
    <td align="center" valign="top" width="50%">
      <b>CEC2017 (100-D) overall Friedman ranking</b>: SAWG achieves the best average rank (<code>1.14</code>, Friedman &chi;&sup2; = 177.4740, <i>p</i> = 1.7061 &times; 10<sup>&minus;33</sup>).
      <br /><br />
      <img src="figure/cec2017(100D)Lollipop%20Chart.png" width="100%" style="zoom:100%;" alt="cec2017(100D)Lollipop Chart.png" />
    </td>
    <td align="center" valign="top" width="50%">
      <b>CEC2017 (100-D) per-function Friedman rank radar plots</b>: smaller enclosed area indicates consistently lower (better) rank across test functions.
      <br /><br />
      <img src="figure/cec2017(100D)radar.png" width="100%" style="zoom:100%;" alt="cec2017(100D)radar.png" />
    </td>
  </tr>
</table>

---

<table>
  <tr>
    <td align="center" valign="top" width="50%">
      <b>CEC2020 (100-D) convergence curves</b>: compares SAWG against 9 baseline algorithms across F1–F3 and F5–F10.
      <br /><br />
      <img src="figure/cec2020(D100)cc.png" width="100%" style="zoom:100%;" alt="cec2020(D100)cc.png" />
    </td>
    <td align="center" valign="top" width="50%">
      <b>CEC2020 (100-D) stability boxplots</b>: fitness distributions across 30 independent runs on F1–F3 and F5–F10.
      <br /><br />
      <img src="figure/cec2020(D100)stb.png" width="100%" style="zoom:100%;" alt="cec2020(D100)stb.png" />
    </td>
  </tr>
</table>

---

**Qualitative analysis on CEC2020 functions (F1–F4)**: each strip shows the 3D landscape, 2D search history, average fitness, 1st-dimension trajectory, convergence curve, and exploration–exploitation ratio.

<table>
  <tr>
    <td align="center" valign="top" width="50%">
      <b>F1 (Unimodal)</b>
      <br /><br />
      <img src="figure/dingxing1.png" width="100%" style="zoom:100%;" alt="dingxing1.png" />
    </td>
    <td align="center" valign="top" width="50%">
      <b>F2 (Multimodal)</b>
      <br /><br />
      <img src="figure/dingxing2.png" width="100%" style="zoom:100%;" alt="dingxing2.png" />
    </td>
  </tr>
  <tr>
    <td align="center" valign="top" width="50%">
      <b>F3 (Multimodal)</b>
      <br /><br />
      <img src="figure/dingxing3.png" width="100%" style="zoom:100%;" alt="dingxing3.png" />
    </td>
    <td align="center" valign="top" width="50%">
      <b>F4 (Multimodal)</b>
      <br /><br />
      <img src="figure/dingxing4.png" width="100%" style="zoom:100%;" alt="dingxing4.png" />
    </td>
  </tr>
</table>

<details>
<summary><b>More Qualitative Analysis (F5–F10) — click to expand</b></summary>

<table>
  <tr>
    <td align="center" valign="top" width="50%">
      <b>F5 (Hybrid)</b>
      <br /><br />
      <img src="figure/dingxing5.png" width="100%" style="zoom:100%;" alt="dingxing5.png" />
    </td>
    <td align="center" valign="top" width="50%">
      <b>F6 (Hybrid)</b>
      <br /><br />
      <img src="figure/dingxing6.png" width="100%" style="zoom:100%;" alt="dingxing6.png" />
    </td>
  </tr>
  <tr>
    <td align="center" valign="top" width="50%">
      <b>F7 (Hybrid)</b>
      <br /><br />
      <img src="figure/dingxing7.png" width="100%" style="zoom:100%;" alt="dingxing7.png" />
    </td>
    <td align="center" valign="top" width="50%">
      <b>F8 (Composite)</b>
      <br /><br />
      <img src="figure/dingxing8.png" width="100%" style="zoom:100%;" alt="dingxing8.png" />
    </td>
  </tr>
  <tr>
    <td align="center" valign="top" width="50%">
      <b>F9 (Composite)</b>
      <br /><br />
      <img src="figure/dingxing9.png" width="100%" style="zoom:100%;" alt="dingxing9.png" />
    </td>
    <td align="center" valign="top" width="50%">
      <b>F10 (Composite)</b>
      <br /><br />
      <img src="figure/dingxing10.png" width="100%" style="zoom:100%;" alt="dingxing10.png" />
    </td>
  </tr>
</table>

</details>

---

### Main Table

**Table 2 — Wilcoxon rank-sum test (Holm-corrected) summary on CEC2020**: pairwise win/tie/loss (`+ / ≈ / -`) results across 10-D, 30-D, 50-D, and 100-D.

<img src="figure/Table_02_p19.png" style="zoom:100%;" alt="Table_02_p19.png" />

## Repository Layout

Folders marked `(local only)` are ignored by `.gitignore` and are neither redistributed nor committed.

```text
SAWG/
├── README.md, README_CN.md, SAWG.png, CITATION.cff, LICENSE, THIRD_PARTY_NOTICES.md, .gitignore
├── figure/                                   # Published paper figures & tables
├── setup.m, demo.m
├── algorithms/
│   ├── SAWG.m, initialization.m              # Core optimizer & clean-room initialization
│   └── baselines/                            # 9-baseline provenance, registration & contract checks
│       ├── README.md
│       ├── register_baselines.m
│       ├── validate_baselines.m
│       └── external/                         # (local only) third-party baseline .m files
├── benchmarks/                               # CEC2017/2020 wrappers, manifests & engineering definitions
│   ├── CEC_SETUP.md
│   ├── cec_input_manifest.csv                # SHA-256 manifest for 493 official CEC2017/2020 input_data TXTs
│   ├── cec_reference_values.csv              # 156 fixed-input numerical regression references
│   ├── cec_build_helper.m, cec_validate_helper.m
│   ├── CEC2017/                              # CEC17_D{10,30,50,100}.m, build_mex.m, validate_cec2017.m
│   ├── CEC2020/                              # CEC20_D{10,30,50,100}.m, build_mex.m, validate_cec2020.m
│   └── engineering/                          # engineering_problems.m (12 definitions, 8 published), evaluate_engineering_constraints.m
├── experiments/statistics/                   # Pure-CSV Friedman ranking & Wilcoxon summary scripts
├── analysis/                                 # Radar chart, lollipop chart & LaTeX table exporters
├── results/summary/                          # Published CEC2017/2020, 8-problem engineering & Wilcoxon CSVs
├── tests/                                    # Standalone MATLAB verification suite
└── outputs/                                  # (local only) runtime logs, exported figures/tables & build temps
```

## Requirements and Dependencies

- **MATLAB**: verified on Windows (`PCWIN64`), MATLAB R2025b.
- **Statistics and Machine Learning Toolbox** (required):
  - `random('Normal', ...)` inside the local `levy` helper (`algorithms/SAWG.m`).
  - `tiedrank` and `friedman` in `experiments/statistics/`.
- **Deep Learning Toolbox** (optional): required only if validating an unmodified external `RIME.m` that calls `normr()`.
- **Local third-party dependencies (not redistributed)**:
  - **9 baseline algorithms** (`GWO`, `TOC`, `PSO`, `HHO`, `PGA`, `RIME`, `SAO`, `SOO`, `WOA`): see `algorithms/baselines/README.md`.
  - **CEC 2017 / 2020 C++ sources and 493 `input_data/*.txt` files**: see `benchmarks/CEC_SETUP.md`.

## Quick Start (Zero External Dependencies)

From the repository root in MATLAB:

```matlab
% 1. Configure MATLAB paths
setup

% 2. Run minimal standalone SAWG example (10D shifted sphere, rng(42,'twister'))
demo
```

Pure-CSV statistical analyses, plots, and verification suites run directly without external baselines or CEC data:

```matlab
% Pure-CSV Friedman ranking and Wilcoxon summary reproduction
fr = run_friedman_analysis();
wx = run_wilcoxon_summary();

% Verification suite (logs written to outputs/)
run(fullfile('tests', 'verify_sawg.m'))
run(fullfile('tests', 'verify_statistics.m'))
run(fullfile('tests', 'verify_engineering.m'))
run(fullfile('tests', 'verify_cec_and_baselines.m'))
```

## Function Interface

```matlab
[fbest, pbest, cg] = SAWG(N, T, lb, ub, dim, fobj)
```

| Parameter / Output | Description |
|---|---|
| `N` | Population size (integer $\ge 3$) |
| `T` | Maximum number of iterations (positive integer) |
| `lb`, `ub` | Lower and upper bounds (scalar or `1 × dim` row vector) |
| `dim` | Problem dimensionality (positive integer) |
| `fobj` | Objective handle accepting a `1 × dim` row vector and returning a scalar fitness value to minimize |
| `fbest` | Best objective value found |
| `pbest` | Best decision vector found (`1 × dim`) |
| `cg` | Best-so-far convergence curve across iterations (`1 × T`) |

## Verification Matrix

Verified on Windows (`PCWIN64`), MATLAB R2025b Update 5 (`25.2.0.3177638`) with Statistics and Machine Learning Toolbox:

| Verification Suite | Scope | Result |
|---|---|---|
| `tests/verify_sawg.m` | Path resolution, scalar/vector `initialization` & RNG state, `SAWG` bounds/monotonicity/determinism, `demo()` | PASS (12/12; `demo()` `fbest = 1`, `0.036 s`) |
| `tests/verify_statistics.m` | 72/72 summary CSV SHA-256 manifests, 10 pure-CSV Friedman tests, Tables 1–2 Wilcoxon counts, LaTeX export, headless radar/lollipop PNG export | PASS (15/15; CEC2017 SAWG ranks `1.52 -> 1.14`, CEC2020 `1.90 -> 1.40`, Engineering Mean `1.94` / Std `2.06`, `#1` across all 10 settings) |
| `tests/verify_engineering.m` | 12 engineering definitions & constraint evaluator parity, negative length guard, 8 published-problem SAWG smoke runs | PASS (11/11) |
| `tests/verify_cec_and_baselines.m` (zero-dep) | 8 CEC wrappers, invalid ID guards, manifest/reference row counts, graceful missing-local-data handling, 9-baseline registry | PASS (9/9) |
| `tests/verify_cec_and_baselines.m` (local CEC data) | 328 CEC2017 + 165 CEC2020 `input_data` SHA-256, directory-switch reload, 156 fixed-input MEX numerical references | PASS (493/493 hashes, 116/116 CEC2017 `maxRelErr = 4.215e-15`, 40/40 CEC2020 `maxRelErr = 2.682e-15`) |

## Citation

Machine-readable citation metadata is provided in [CITATION.cff](CITATION.cff). To cite the published article:

```bibtex
@article{xie2026sawg,
  author  = {Xie, Yuhang and Li, Wei and Zhong, Cheng and Gao, Shang and Xu, Kai and Tu, Juanjuan and Qin, Bin},
  title   = {Self-Adaptive AdamW-Guided Optimization: A Learning-Driven Metaheuristic for Solving Complex Real-World Engineering Problems},
  journal = {Entropy},
  volume  = {28},
  number  = {6},
  pages   = {660},
  year    = {2026},
  doi     = {10.3390/e28060660},
  url     = {https://www.mdpi.com/1099-4300/28/6/660}
}
```

## License

Original code and documentation authored by Yuhang Xie in this repository are licensed under the **MIT License** (`Copyright (c) 2026 Yuhang Xie`); see [LICENSE](LICENSE). Third-party software, benchmark, and toolbox boundaries are detailed in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
