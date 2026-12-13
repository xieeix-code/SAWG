# CEC 2017 / 2020 Local Setup and MEX Verification Guide

To keep this repository lightweight and respect third-party licensing boundaries, the upstream `cec17_func.cpp` and `cec20_func.cpp` sources, compiled MEX binaries (`*.mex*`), and the 493 `input_data/*.txt` files (52.86 MiB) are **not redistributed** here. All local benchmark data and compiled binaries placed under `benchmarks/CEC*/` are ignored by `.gitignore`.

This repository provides:

- Clean-room MATLAB dimension wrappers (`CEC17_D{10,30,50,100}.m`, `CEC20_D{10,30,50,100}.m`)
- Per-year MEX build helpers (`build_mex.m`) and validators (`validate_cec2017.m`, `validate_cec2020.m`)
- SHA-256 input manifest (`benchmarks/cec_input_manifest.csv`, 493 archived files)
- Fixed-input numerical reference table (`benchmarks/cec_reference_values.csv`, 156 entries)

## 1. Official Upstream Sources

Download the official C/C++ MEX sources and `input_data/` directories from P. N. Suganthan's CEC benchmark repositories:

| Suite | Official Repository | Local Target Directory | Required Files |
|---|---|---|---|
| CEC2017 | [P-N-Suganthan/CEC2017-BoundContrained](https://github.com/P-N-Suganthan/CEC2017-BoundContrained) | `benchmarks/CEC2017/` | `cec17_func.cpp`, `input_data/` (328 TXT files) |
| CEC2020 | [P-N-Suganthan/2020-Bound-Constrained-Opt-Benchmark](https://github.com/P-N-Suganthan/2020-Bound-Constrained-Opt-Benchmark) | `benchmarks/CEC2020/` | `cec20_func.cpp`, `input_data/` (165 TXT files) |

**Version check**: Run `validate_cec2017()` and `validate_cec2020()` to verify every downloaded `input_data/*.txt` file against `benchmarks/cec_input_manifest.csv`. Any missing, extra, or hash-mismatched files are reported explicitly.

**Do not flatten `input_data/` across years**: multiple filenames appear in both CEC2017 and CEC2020 with different contents. Always keep each suite's `input_data/` isolated in its own year folder.

## 2. Recommended Local C++ Patches Before Compiling

Before running `build_mex`, inspect your local copies of `cec17_func.cpp` and `cec20_func.cpp` and apply these portability and safety patches as needed:

1. **Cross-platform header (`<malloc.h>` → `<stdlib.h>`)**: Upstream sources include `<malloc.h>`, which is unavailable on macOS/Clang toolchains. Replace with `#include <stdlib.h>` (automatically handled in a temporary build copy on macOS when `'PatchMallocHeader', true` is set).
2. **Fail fast on `fopen` failure**: Upstream code calls `printf` on `fopen == NULL` and proceeds to `fscanf(NULL, ...)`, crashing MATLAB. Replace with `mexErrMsgIdAndTxt` and always close file pointers with `fclose(fpt)`.
3. **Check `fscanf` return counts and release cached buffers**: Verify each `fscanf` call returns `1`, free `SS` before reallocating across function/dimension switches, and register a `mexAtExit` cleanup handler.
4. **CEC2017 F20 (`hf10`) data group count**: Upstream `if (func_num < 20)` routes `F20` into the 10-group composite reader even though archived `M_20_D*.txt` and `shift_data_20.txt` hold only **1** group. Restrict reading to `func_num <= 20` (1 group) rather than reading past EOF.

## 3. Compile MEX and Validate

From MATLAB in the repository root:

```matlab
% Build per year (invoke by explicit path; never call bare build_mex)
run(fullfile('benchmarks', 'CEC2017', 'build_mex.m'))
run(fullfile('benchmarks', 'CEC2020', 'build_mex.m'))

% Validate SHA-256 manifest, directory-switch reload, and fixed-input regression
r17 = validate_cec2017();
r20 = validate_cec2020();
```

## 4. Working Directory and Caching Notes

- Both CEC MEX evaluators open `input_data/` relative to MATLAB's current working directory (`pwd`) and cache matrices in static globals keyed only by `(dim, func_num)`.
- Always switch `pwd` to the target `benchmarks/CEC20XX/` directory (restoring with `onCleanup`) and execute `clear('cec17_func')` or `clear('cec20_func')` when switching benchmark folders.

## 5. Platform Compatibility Matrix

| Platform | Status | Notes |
|---|---|---|
| Windows (`PCWIN64`, MATLAB R2025b Update 5) | Verified (archived MEX + manifest + 156 fixed-input references) | See `benchmarks/cec_reference_values.csv` |
| Linux (`GLNXA64`) | Not tested in this release | Requires local GCC/Clang `build_mex` and `validate_cec*` run |
| macOS (`MACA64` / `MACI64`) | Not tested in this release | Requires `<stdlib.h>` patch before `build_mex` |
