# SAWG

[English](README.md) | [简体中文](README_CN.md)

**SAWG（自适应 AdamW 引导优化算法，Self-Adaptive AdamW-Guided Optimization）** 的官方 MATLAB 实现与论文复现包，对应发表于 *Entropy* 的论文：

> Yuhang Xie, Wei Li, Cheng Zhong, Shang Gao, Kai Xu, Juanjuan Tu, and Bin Qin, "Self-Adaptive AdamW-Guided Optimization: A Learning-Driven Metaheuristic for Solving Complex Real-World Engineering Problems," *Entropy*, vol. 28, no. 6, art. 660, 2026. DOI: [10.3390/e28060660](https://doi.org/10.3390/e28060660)

## 研究海报（Poster）

<img src="SAWG.png" style="zoom:100%;" alt="SAWG.png" />

## 算法简介

SAWG 将深度学习优化器 AdamW 的动力学特性嵌入无梯度群体智能搜索框架，面向连续及带约束黑盒优化问题，核心机制包括三部分：

- **群体代理梯度引导**：按迭代进度与个体排名权重融合种群均值方向与精英方向，经归一化构造可计算的代理梯度信号。
- **动态余弦退火 AdamW 更新**：为每个个体维护一阶与二阶矩估计 $(m, v)$，结合解耦权重衰减与动态余弦退火学习率/权重衰减调度，嵌入递归线状态交互更新。
- **Sigmoid 调度 Lévy 补偿与停滞感知 OBL 重启**：以 Sigmoid 概率在精英解邻域触发 Mantegna Lévy 跳跃补偿；当相对改进停滞达到阈值时，对最差比例个体执行反向学习（OBL）重启并重置动量状态。

## 主要实验结果

### 主图展示

<table>
  <tr>
    <td align="center" valign="top" width="50%">
      <b>CEC2017（100 维）Friedman 综合排名棒棒糖图</b>：SAWG 均秩 <code>1.14</code> 居首（Friedman &chi;&sup2; = 177.4740，<i>p</i> = 1.7061 &times; 10<sup>&minus;33</sup>）。
      <br /><br />
      <img src="figure/cec2017(100D)Lollipop%20Chart.png" width="100%" style="zoom:100%;" alt="cec2017(100D)Lollipop Chart.png" />
    </td>
    <td align="center" valign="top" width="50%">
      <b>CEC2017（100 维）逐函数 Friedman 排名雷达图</b>：多边形包围面积越小表示在各测试函数上的排名越稳定靠前。
      <br /><br />
      <img src="figure/cec2017(100D)radar.png" width="100%" style="zoom:100%;" alt="cec2017(100D)radar.png" />
    </td>
  </tr>
</table>

---

<table>
  <tr>
    <td align="center" valign="top" width="50%">
      <b>CEC2020（100 维）收敛曲线对比</b>：展示 SAWG 与 9 种基线算法在 F1–F3 与 F5–F10 共 9 个测试函数上的收敛过程。
      <br /><br />
      <img src="figure/cec2020(D100)cc.png" width="100%" style="zoom:100%;" alt="cec2020(D100)cc.png" />
    </td>
    <td align="center" valign="top" width="50%">
      <b>CEC2020（100 维）稳定性箱线图</b>：展示 F1–F3 与 F5–F10 上 30 次独立运行的适应度分布。
      <br /><br />
      <img src="figure/cec2020(D100)stb.png" width="100%" style="zoom:100%;" alt="cec2020(D100)stb.png" />
    </td>
  </tr>
</table>

---

**CEC2020 函数定性分析（$F_1$–$F_4$）**：每张横图依次展示三维函数形貌、搜索历史分布、平均适应度、第一维轨迹、收敛曲线及探索/开发比例变化。

<table>
  <tr>
    <td align="center" valign="top" width="50%">
      <b>F1（单峰函数）</b>
      <br /><br />
      <img src="figure/dingxing1.png" width="100%" style="zoom:100%;" alt="dingxing1.png" />
    </td>
    <td align="center" valign="top" width="50%">
      <b>F2（多峰函数）</b>
      <br /><br />
      <img src="figure/dingxing2.png" width="100%" style="zoom:100%;" alt="dingxing2.png" />
    </td>
  </tr>
  <tr>
    <td align="center" valign="top" width="50%">
      <b>F3（多峰函数）</b>
      <br /><br />
      <img src="figure/dingxing3.png" width="100%" style="zoom:100%;" alt="dingxing3.png" />
    </td>
    <td align="center" valign="top" width="50%">
      <b>F4（多峰函数）</b>
      <br /><br />
      <img src="figure/dingxing4.png" width="100%" style="zoom:100%;" alt="dingxing4.png" />
    </td>
  </tr>
</table>

<details>
<summary><b>展开查看其余定性分析图（F5–F10）</b></summary>

<table>
  <tr>
    <td align="center" valign="top" width="50%">
      <b>F5（混合函数）</b>
      <br /><br />
      <img src="figure/dingxing5.png" width="100%" style="zoom:100%;" alt="dingxing5.png" />
    </td>
    <td align="center" valign="top" width="50%">
      <b>F6（混合函数）</b>
      <br /><br />
      <img src="figure/dingxing6.png" width="100%" style="zoom:100%;" alt="dingxing6.png" />
    </td>
  </tr>
  <tr>
    <td align="center" valign="top" width="50%">
      <b>F7（混合函数）</b>
      <br /><br />
      <img src="figure/dingxing7.png" width="100%" style="zoom:100%;" alt="dingxing7.png" />
    </td>
    <td align="center" valign="top" width="50%">
      <b>F8（组合函数）</b>
      <br /><br />
      <img src="figure/dingxing8.png" width="100%" style="zoom:100%;" alt="dingxing8.png" />
    </td>
  </tr>
  <tr>
    <td align="center" valign="top" width="50%">
      <b>F9（组合函数）</b>
      <br /><br />
      <img src="figure/dingxing9.png" width="100%" style="zoom:100%;" alt="dingxing9.png" />
    </td>
    <td align="center" valign="top" width="50%">
      <b>F10（组合函数）</b>
      <br /><br />
      <img src="figure/dingxing10.png" width="100%" style="zoom:100%;" alt="dingxing10.png" />
    </td>
  </tr>
</table>

</details>

---

### 主表展示

**Table 2 — CEC2020（10D / 30D / 50D / 100D）Wilcoxon 秩和检验汇总表（经 Holm 校正）**：按函数类别统计 SAWG 与 9 种基线算法的胜/平/负（`+ / ≈ / -`）数量。

<img src="figure/Table_02_p19.png" style="zoom:100%;" alt="Table_02_p19.png" />

## 仓库结构

标为`（仅本地）`的目录与文件已纳入 `.gitignore`，本仓库不直接再分发，也不会提交入库。

```text
SAWG/
├── README.md、README_CN.md、SAWG.png、CITATION.cff、LICENSE、THIRD_PARTY_NOTICES.md、.gitignore
├── figure/                                   # 正式论文图表截图
├── setup.m、demo.m
├── algorithms/
│   ├── SAWG.m、initialization.m              # 核心主函数与独立初始化函数
│   └── baselines/                            # 9 个对比算法来源、注册与契约校验
│       ├── README.md
│       ├── register_baselines.m
│       ├── validate_baselines.m
│       └── external/                         # （仅本地）第三方对比算法 .m 实现
├── benchmarks/                               # CEC2017/2020 接口、校验清单与工程题定义
│   ├── CEC_SETUP.md
│   ├── cec_input_manifest.csv                # 493 个官方 CEC2017/2020 input_data TXT 的 SHA-256 清单
│   ├── cec_reference_values.csv              # 156 条固定输入数值回归参考值
│   ├── cec_build_helper.m、cec_validate_helper.m
│   ├── CEC2017/                              # CEC17_D{10,30,50,100}.m、build_mex.m、validate_cec2017.m
│   ├── CEC2020/                              # CEC20_D{10,30,50,100}.m、build_mex.m、validate_cec2020.m
│   └── engineering/                          # engineering_problems.m（12 题定义，论文采用 8 题）、evaluate_engineering_constraints.m
├── experiments/statistics/                   # 纯 CSV Friedman 排名与 Wilcoxon 汇总脚本
├── analysis/                                 # 雷达图、棒棒糖图与 LaTeX 表格导出工具
├── results/summary/                          # 论文发布的 CEC2017/2020、8 工程题与 Wilcoxon CSV
├── tests/                                    # 独立 MATLAB 验证测试套件
└── outputs/                                  # （仅本地）运行日志、导出图表与临时编译文件
```

## 运行环境与依赖

- **MATLAB**：在 Windows（`PCWIN64`）MATLAB R2025b 下验证。
- **Statistics and Machine Learning Toolbox**（必需）：
  - `algorithms/SAWG.m` 局部函数 `levy` 中的 `random('Normal', ...)`；
  - `experiments/statistics/` 中的 `tiedrank` 与 `friedman`。
- **Deep Learning Toolbox**（可选）：仅在校验未修改版外部 `RIME.m`（调用 `normr()`）时需要。
- **本地第三方依赖（不随仓库再分发）**：
  - **9 个对比算法**（`GWO`、`TOC`、`PSO`、`HHO`、`PGA`、`RIME`、`SAO`、`SOO`、`WOA`）：详见 `algorithms/baselines/README.md`。
  - **CEC 2017 / 2020 C++ 源码与 493 个 `input_data/*.txt`**：详见 `benchmarks/CEC_SETUP.md`。

## 快速开始（零外部依赖）

在 MATLAB 中切换至仓库根目录后直接运行：

```matlab
% 1. 配置仓库路径
setup

% 2. 运行最小独立示例（10D 平移球面函数，rng(42,'twister')）
demo
```

无需外部对比算法或 CEC 数据，即可直接复现纯 CSV 统计分析、绘图及验收测试：

```matlab
% 纯 CSV Friedman 排名检验与 Wilcoxon 汇总复现
fr = run_friedman_analysis();
wx = run_wilcoxon_summary();

% 运行验收测试套件（日志输出至 outputs/）
run(fullfile('tests', 'verify_sawg.m'))
run(fullfile('tests', 'verify_statistics.m'))
run(fullfile('tests', 'verify_engineering.m'))
run(fullfile('tests', 'verify_cec_and_baselines.m'))
```

## 主函数接口

```matlab
[fbest, pbest, cg] = SAWG(N, T, lb, ub, dim, fobj)
```

| 参数 / 返回值 | 说明 |
|---|---|
| `N` | 种群规模（整数，且 $\ge 3$） |
| `T` | 最大迭代次数（正整数） |
| `lb`、`ub` | 搜索下界与上界（标量或 `1 × dim` 行向量） |
| `dim` | 问题维度（正整数） |
| `fobj` | 目标函数句柄，输入 `1 × dim` 行向量，返回待最小化的标量适应度值 |
| `fbest` | 最优目标函数值 |
| `pbest` | 最优解向量（`1 × dim`） |
| `cg` | 逐代最优收敛曲线（`1 × T`） |

## 实测验证矩阵

在 Windows（`PCWIN64`）、MATLAB R2025b Update 5（`25.2.0.3177638`）及 Statistics and Machine Learning Toolbox 环境下全部通过：

| 验证套件 | 覆盖范围 | 实测结果 |
|---|---|---|
| `tests/verify_sawg.m` | 路径防遮蔽、标量/向量 `initialization` 与 RNG 状态、`SAWG` 边界/单调性/确定性、`demo()` | 通过（12/12；`demo()` `fbest = 1`，耗时 `0.036 s`） |
| `tests/verify_statistics.m` | 72/72 汇总 CSV SHA-256 清单、10 组纯 CSV Friedman 检验、Tables 1–2 Wilcoxon 计数核对、LaTeX 导出、无头雷达图/棒棒糖图导出 | 通过（15/15；CEC2017 均秩 `1.52 → 1.14`，CEC2020 `1.90 → 1.40`，工程 Mean `1.94` / Std `2.06`，全部 10 组均居第 1） |
| `tests/verify_engineering.m` | 12 道工程题定义与约束评估器等价性、维度负向守卫、论文 8 题 `SAWG` 冒烟优化 | 通过（11/11） |
| `tests/verify_cec_and_baselines.m`（零依赖） | 8 个 CEC 维度封装、非法 ID 守卫、清单与参考表行数、缺失本地数据降级、9 基线注册表 | 通过（9/9） |
| `tests/verify_cec_and_baselines.m`（本地 CEC 数据） | 328 份 CEC2017 + 165 份 CEC2020 `input_data` SHA-256、切目录重载、156 条固定输入 MEX 数值回归 | 通过（493/493 哈希匹配，CEC2017 116/116 `maxRelErr = 4.215e-15`，CEC2020 40/40 `maxRelErr = 2.682e-15`） |

## 引用方式

机器可读引用元数据见 [CITATION.cff](CITATION.cff)，论文 BibTeX 如下：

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

## 许可协议

本仓库中由 Yuhang Xie 独立编写的源码与文档采用 **MIT License**（`Copyright (c) 2026 Yuhang Xie`），详见 [LICENSE](LICENSE)。第三方软件、基准与工具箱边界详见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
