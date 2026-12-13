# SAWG

[English](README.md) | [简体中文](README_CN.md)

Official MATLAB implementation and reproducibility package for **SAWG (Self-Adaptive AdamW-Guided Optimization)** accompanying the *Entropy* article:

> Yuhang Xie, Wei Li, Cheng Zhong, Shang Gao, Kai Xu, Juanjuan Tu, and Bin Qin, "Self-Adaptive AdamW-Guided Optimization: A Learning-Driven Metaheuristic for Solving Complex Real-World Engineering Problems," *Entropy*, vol. 28, no. 6, art. 660, 2026. DOI: [10.3390/e28060660](https://doi.org/10.3390/e28060660)

## Overview

SAWG embeds gradient-learning dynamics from the AdamW optimizer into a derivative-free swarm framework for continuous and constrained black-box optimization:

- **Population-based pseudo-gradient guidance**: combines the population mean direction and elite-guided direction via an iteration- and rank-weighted schedule, normalized into a directional pseudo-gradient signal.
- **AdamW-style adaptive moment update with cosine annealing**: maintains per-individual first- and second-order moments $(m, v)$ with decoupled weight decay and dynamic cosine-annealed learning-rate/weight-decay schedules, embedded in a recursive line-state interaction step.
- **Sigmoid-scheduled Lévy compensation and stagnation-aware OBL restart**: applies Mantegna Lévy jumps around the elite solution and triggers opposition-based learning (OBL) restarts with moment resets on the worst-ranked individuals whenever relative improvement stalls.

## Repository Layout

Folders marked `(local only)` are ignored by `.gitignore` and are neither redistributed nor committed.

```text
SAWG/
├── README.md, README_CN.md, CITATION.cff, LICENSE, THIRD_PARTY_NOTICES.md, .gitignore
├── setup.m, demo.m
├── algorithms/
│   ├── SAWG.m, initialization.m              # Core optimizer & clean-room initialization
│   └── baselines/                            # (Commit 2) 9-baseline provenance, registration & contract checks
│       ├── README.md
│       ├── register_baselines.m
│       ├── validate_baselines.m
│       └── external/                         # (local only) third-party baseline .m files
├── benchmarks/                               # (Commit 2) CEC2017/2020 wrappers, manifests, engineering definitions
│   ├── CEC_SETUP.md
│   ├── cec_input_manifest.csv                # SHA-256 manifest for 493 official CEC2017/2020 input_data TXTs
│   ├── cec_reference_values.csv              # Fixed-input numerical regression references
│   ├── cec_build_helper.m, cec_validate_helper.m
│   ├── CEC2017/                              # CEC17_D{10,30,50,100}.m, build_mex.m, validate_cec2017.m
│   ├── CEC2020/                              # CEC20_D{10,30,50,100}.m, build_mex.m, validate_cec2020.m
│   └── engineering/                          # engineering_problems.m (12 definitions, 8 published), evaluate_engineering_constraints.m
├── experiments/statistics/                   # (Commit 3) Pure-CSV Friedman ranking & Wilcoxon summary scripts
├── analysis/                                 # (Commit 3) Radar chart, lollipop chart & LaTeX table exporters
├── results/summary/                          # (Commit 3) Published CEC2017/2020, 8-problem engineering & Wilcoxon CSVs
├── tests/                                    # (Commit 4) Standalone MATLAB verification suite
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

Once statistical and verification modules are present (Commits 3–4), pure-CSV statistical analyses, plots, and tests run directly without external baselines or CEC data:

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

## Scope and Verification Matrix

This public release distributes the core SAWG optimizer, benchmark/constraint definitions, external validator tools, and pure-CSV statistical and plotting reproduction scripts aligned with the published *Entropy* tables (CEC2017 10/30/50/100D, CEC2020 10/30/50/100D, and the 8 published engineering problems `[1, 2, 4, 6, 7, 8, 11, 12]`). Verification results will be updated upon completion of the Commit 4 MATLAB R2025b test suite.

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
