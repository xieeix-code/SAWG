# Baseline Algorithms (Local External Configuration)

This repository does **not** redistribute third-party baseline implementations whose upstream redistribution licenses have not been verified. Place locally obtained baseline `.m` files inside `algorithms/baselines/external/` (ignored by Git via `.gitignore`) and verify interface compatibility with `register_baselines()` and `validate_baselines()`.

## Expected Function Contract

Every baseline algorithm must expose the same MATLAB signature as `SAWG`:

```matlab
[BestFit, BestPos, ConvCurve] = Alg(N, T, lb, ub, dim, fobj)
```

| Argument / Return | Requirement |
|---|---|
| `N`, `T`, `dim` | Positive integer scalars (population size, maximum iterations, problem dimension) |
| `lb`, `ub` | Lower and upper bounds: must accept **both** scalar bounds and `1 × dim` row-vector bounds |
| `fobj` | Objective function handle accepting a `1 × dim` row vector and returning a scalar fitness value to minimize |
| `BestFit` | Finite scalar best objective value found |
| `BestPos` | Finite `1 × dim` row vector satisfying `lb <= BestPos <= ub` |
| `ConvCurve` | Finite `1 × T` convergence history vector |

## Baseline Provenance Registry

| Algorithm | Paper Reference & DOI | Redistribution Status | Implementation Notes |
|---|---|---|---|
| `GWO` | S. Mirjalili, S. M. Mirjalili, A. Lewis, *Adv. Eng. Softw.*, 2014, 69:46–61, DOI: [10.1016/j.advengsoft.2013.12.007](https://doi.org/10.1016/j.advengsoft.2013.12.007) | Not redistributed (no verified upstream license header in archive) | Obtain official author distribution (`GWO.m`) |
| `TOC` | M. Braik et al., *Artif. Intell. Rev.*, 2025, 58:123, DOI: [10.1007/s10462-025-11118-9](https://doi.org/10.1007/s10462-025-11118-9) | Not redistributed (no verified license header in archive) | Official author release |
| `PSO` | Kennedy & Eberhart (1995); cited via M. Radwan et al., *Swarm Evol. Comput.*, 2025, 94:101865, DOI: [10.1016/j.swevo.2025.101865](https://doi.org/10.1016/j.swevo.2025.101865) | Not redistributed (archive provenance unverified) | Ensure function header matches `PSO.m` and supports both scalar and vector bounds |
| `HHO` | A. A. Heidari et al., *Future Gener. Comput. Syst.*, 2019, 97:849–872, DOI: [10.1016/j.future.2019.02.028](https://doi.org/10.1016/j.future.2019.02.028) | Not redistributed (no verified license header in archive) | Obtain official author release (`HHO.m`) |
| `PGA` | V. K. Bohat et al., *Knowl.-Based Syst.*, 2025, 322:113548, DOI: [10.1016/j.knosys.2025.113548](https://doi.org/10.1016/j.knosys.2025.113548) | Not redistributed (no verified license header in archive) | Accepts scalar and `1 × dim` row bounds |
| `RIME` | H. Su et al., *Neurocomputing*, 2023, 532:183–214, DOI: [10.1016/j.neucom.2023.02.010](https://doi.org/10.1016/j.neucom.2023.02.010) | Not redistributed (header stripped in archive) | Upstream calls `normr()`, requiring Deep Learning Toolbox unless normalized manually |
| `SAO` | L. Deng, S. Liu, *Expert Syst. Appl.*, 2023, 225:120069, DOI: [10.1016/j.eswa.2023.120069](https://doi.org/10.1016/j.eswa.2023.120069) | Not redistributed (no verified license header in archive) | `Na = N/2` requires even `N` |
| `SOO` | A. Rodan et al., *Intell. Syst. Appl.*, 2025, 27:200558, DOI: [10.1016/j.iswa.2025.200558](https://doi.org/10.1016/j.iswa.2025.200558) | Not redistributed (no verified license header in archive) | Official author release (`SOO.m`) |
| `WOA` | S. Mirjalili, A. Lewis, *Adv. Eng. Softw.*, 2016, 95:51–67, DOI: [10.1016/j.advengsoft.2016.01.008](https://doi.org/10.1016/j.advengsoft.2016.01.008) | Not redistributed (no verified license header in archive) | Obtain official author distribution (`WOA.m`) |

## Registration and Validation Workflow

1. Place locally obtained `.m` files (`GWO.m`, `TOC.m`, `PSO.m`, `HHO.m`, `PGA.m`, `RIME.m`, `SAO.m`, `SOO.m`, `WOA.m`) into `algorithms/baselines/external/` (never commit this folder).
2. Register and inspect resolved paths:
   ```matlab
   reg = register_baselines();
   ```
3. Validate scalar and vector bound contract compliance:
   ```matlab
   val = validate_baselines();
   ```
