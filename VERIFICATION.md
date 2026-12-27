# 复现与核验 / Reproduction and verification

> **核验日期**：`2026-12-27`（UTC）  
> **核验范围**：本文件记录 `Helton091/vdw-w313-exact-negrup-v3-lean4` 的锁定工具链与 9 包 Mathlib 清单、上游 C++17 证明流与核心引擎 SHA-256 复现核对、全部 24 个 Lean 4.36.0 模块的 24+3 静态守卫与逐文件 SHA-256、6 进程并行冷编译与汇编耗时、独立 `lake build` 冒烟测试、全部 37 条核心声明的 `#print axioms` 输出，以及本地内核级 `Lean.Kernel.isDefEq` + `structEq` Comparator 审计结果。

---

## 1. 锁定环境与上游可复现摘要

| 项目 | 锁定值 / 摘要 | 说明 |
| --- | --- | --- |
| **发布仓库** | `Helton091/vdw-w313-exact-negrup-v3-lean4` | 根目录扁平化 Palomar 工程（`24` 个 `.lean` 模块） |
| **Lean 工具链** | `leanprover/lean4:v4.36.0` ([`lean-toolchain`](lean-toolchain)) | 与 `google-deepmind/formal-conjectures` HEAD 一致 |
| **Mathlib 锁定提交** | `leanprover-community/mathlib4 @ fc4f59e577feb1a4956671bc04ac18aaaf8cd842` | 完整 9 包锁定见 [`lake-manifest.json`](lake-manifest.json)，零第三方项目依赖 |
| **核心引擎原始主体 SHA-256** | `1bae98f991889633e97f62e01dcc9a550f4f45a7d262482c7094a47b3b3f9526` (`25,354` B) | [`NegRupEngineV3.lean`](NegRupEngineV3.lean) 仅将第 1 行 `import Init` 替换为 Lean 4.36.0 `module` + `import all Init.Data.Nat.Bitwise.Basic` + `@[expose] public section`，核心算法与证明主体逐字节不变 |
| **原始 24-bit 指令流 SHA-256** | `dd503472efe0374c1449d8c5f4e310b1ee7dde34f61cd1b27d54b5a038efaca1` (`7,629,208` 条小端 `uint32_t`，`30,516,832` B) | 由独立 C++17 生成器 `g++ -O3 -std=c++17 -ffp-contract=off -march=native` 确定性生成并通过独立回放检验（`1,863` 块、`1,648,371` 叶、最大栈深 `26`） |
| **单体参考输入 SHA-256** | `e2bc43baab8d9feb2754ab023c66a5befaa54c495e76feaa5f704ed0b4e6b228` (`50,695,258` B) | 与实验基准精确逐字节吻合 |
| **Palomar 配置** | [`comparator.json`](comparator.json) + [`formalization.yaml`](formalization.yaml) | `definition_names: []`，目标 `["Green14.W_3_13"]` |

---

## 2. 可复制复现命令 / Reproducible commands

```bash
lake exe cache get
lake build
lake env lean VerifyAxioms.lean
```

> 16 个纯 `Init` 分片 [`W313Shard00.lean`](W313Shard00.lean)–[`W313Shard15.lean`](W313Shard15.lean) 彼此完全无依赖，`lake build` 会自动并行编译全部 16 片；单核机器或限核环境下可用 `lake build -j 6` 控制并发数。

---

## 3. 冷编译耗时、静态守卫与本地 Comparator 核验摘要

- **严格编译选项**：全部 23 个非 Challenge 模块均在 `-DwarningAsError=true -DautoImplicit=false -DrelaxedAutoImplicit=false`、**默认 `maxHeartbeats`、零递归深度覆盖、零 `set_option`** 下以 `exit 0` 零警告通过（全部编译产物写入仓库外部临时目录，仓库内零 `.lake/` / `.olean` 残留）：
  - **阶段 A（纯 `Init` 基础，串行）**：`NegRupEngineV3` `1.78s`、`W313States` `1.42s`、`W313Lower` `0.93s`（合计 `4.13s`）。
  - **阶段 B（16 片纯 `Init` 分片，6 进程并行）**：全部 `16 / 16` 分片 **`408.73s`（`6m 48.7s`）** 墙钟完成（单片耗时 `106.74s–154.26s`，CPU 累计 `2,233.75s`；每片公开 `.olean` 仅 **`4,024` 字节**）。
  - **阶段 C（汇编、封装与公理审计，串行）**：`W313Upper` **`0.98s`**、`W313Exact` **`0.89s`**、`Challenge` `6.50s`（仅 1 条预期目标 `sorry` 警告）、`Solution` `6.87s`、`VerifyAxioms` `6.83s`（合计 `22.06s`）。
  - **隔离 `lake build` 冒烟校验**（外部 `--packages` 覆盖，零修改 `upstream/`）：`Challenge` `10.47s`、`NegRupEngineV3` `3.66s`、`W313States` `3.19s`、`W313Lower` `3.07s` 均 `exit 0`。
- **24+3 静态安全守卫**：全部 **`24 / 24`** `.lean` 文件均为纯 LF UTF-8、尾换行、`module` 位于第 1 行（`--deps-json` 均报 `"isModule": true`），最大 `8,212` 行（`≤ 10,000`）、最大 `3,245,677` B（`< 3.10 MiB << 50 MB`）：
  - 全部 `23 / 23` 非 Challenge 文件在源码与原始全文均 **`0 / 24` 基础禁令 + `0 / 3` 扩展禁令（`meta` / `set_option` / `env_extension`）命中**；
  - `Challenge.lean` 仅含 1 处目标 `sorry`（`1 / 24` 基础 + `0 / 3` 扩展）。
- **本地内核级 Palomar Comparator 校验**（`11.29s`，`exit 0`）：
  - 全部 **`4 / 4` 传递本地定义**（`Set.IsAPOfLengthWith`、`Set.IsAPOfLength`、`Green14.mixedMonoAPGuaranteeSet`、`Green14.W`）：`levelEq=true`, `typeStructEq=true`, `typeDefEq=true`, `valEq=true`；
  - 目标定理 **`Green14.W_3_13`**：`levelEq=true`, `structEq=true`, `defEq=true`, `axioms=[Quot.sound, Classical.choice, propext]`, `ok=true`；
  - 纯 `Init` 核心定理 **`NegRupV3.X13`**：`axioms=[propext]`, `solePropext=true`；
  - 总判定：**`COMPARATOR_OVERALL_PASS=true`**。

---

## 4. `#print axioms` 审计输出（`37 / 37` 声明）

```text
'NegRupV3.reflect' depends on axioms: [propext]
'NegRupV3.red' depends on axioms: [propext]
'NegRupV3.mirror' depends on axioms: [propext]
'NegRupV3.stepSound' depends on axioms: [propext]
'NegRupV3.chunkSound' depends on axioms: [propext]
'NegRupV3.segSound' depends on axioms: [propext]
'NegRupV3.root' depends on axioms: [propext]
'NegRupV3.join' depends on axioms: [propext]
'NegRupV3.finish' depends on axioms: [propext]
'NegRupV3.sound' depends on axioms: [propext]
'NegRupV3.lower' depends on axioms: [propext]
'W313Shard00.shard_00' depends on axioms: [propext]
'W313Shard01.shard_01' depends on axioms: [propext]
'W313Shard02.shard_02' depends on axioms: [propext]
'W313Shard03.shard_03' depends on axioms: [propext]
'W313Shard04.shard_04' depends on axioms: [propext]
'W313Shard05.shard_05' depends on axioms: [propext]
'W313Shard06.shard_06' depends on axioms: [propext]
'W313Shard07.shard_07' depends on axioms: [propext]
'W313Shard08.shard_08' depends on axioms: [propext]
'W313Shard09.shard_09' depends on axioms: [propext]
'W313Shard10.shard_10' depends on axioms: [propext]
'W313Shard11.shard_11' depends on axioms: [propext]
'W313Shard12.shard_12' depends on axioms: [propext]
'W313Shard13.shard_13' depends on axioms: [propext]
'W313Shard14.shard_14' depends on axioms: [propext]
'W313Shard15.shard_15' depends on axioms: [propext]
'NegRupV3.reach_160_13' depends on axioms: [propext]
'NegRupV3.U13' depends on axioms: [propext]
'NegRupV3.L13' depends on axioms: [propext]
'NegRupV3.X13' depends on axioms: [propext]
'Green14.mem_guaranteeSet_of_unsat' depends on axioms: [propext, Classical.choice, Quot.sound]
'Green14.not_mem_guaranteeSet_of_valid' depends on axioms: [propext, Classical.choice, Quot.sound]
'Green14.W_eq_of_exact' depends on axioms: [propext, Classical.choice, Quot.sound]
'Green14.W_3_13_upper' depends on axioms: [propext, Classical.choice, Quot.sound]
'Green14.W_3_13_lower' depends on axioms: [propext, Classical.choice, Quot.sound]
'Green14.W_3_13' depends on axioms: [propext, Classical.choice, Quot.sound]
```

---

## 5. 全部 24 个 Lean 源文件完整 SHA-256 清单（合计 `131,942` 行 / `51,063,556` 字节）

| 模块 | 块范围 | 行数 | 字节数 | 编译耗时 | SHA-256 (纯 LF UTF-8) |
| --- | --- | ---: | ---: | ---: | --- |
| [`Challenge.lean`](Challenge.lean) | — | `53` | `2,023` | `6.50s` | `d2444415e31d8e71326a58537162ea03ea46a11cb7254a7dd424dbbb4b21b07a` |
| [`NegRupEngineV3.lean`](NegRupEngineV3.lean) | — | `673` | `25,416` | `1.78s` | `e691508770bbf85a3299326c795ea213585297607c134036a041fe04a40d18cb` |
| [`W313States.lean`](W313States.lean) | `b00..b16` | `36` | `30,936` | `1.42s` | `475a5a17254b28e7e5a9251144c11a16c9ca2c4b28a9794d2ee7677a27b73d9c` |
| [`W313Shard00.lean`](W313Shard00.lean) | `0..116` | `8,212` | `3,206,761` | `147.84s` | `5f20677ae2db211d0aa32ca74002479bcdbdd5a1cc447fa4b2e6807b3e607594` |
| [`W313Shard01.lean`](W313Shard01.lean) | `117..233` | `8,212` | `3,242,937` | `147.87s` | `3acc970d23295f5dfc6bb137391019b27785d4cff46e5617f4a600620740d117` |
| [`W313Shard02.lean`](W313Shard02.lean) | `234..350` | `8,212` | `3,245,677` | `146.87s` | `2e615629797e90005e57423a544fb122f866ec6cd85c5bdc22c535812bef85ff` |
| [`W313Shard03.lean`](W313Shard03.lean) | `351..467` | `8,212` | `3,223,228` | `148.74s` | `00e38d6932be6e55b8d663de1ca38cd8340fd170bc78dbaaa4e98ef6a9c8943e` |
| [`W313Shard04.lean`](W313Shard04.lean) | `468..584` | `8,212` | `3,219,080` | `146.84s` | `b5097d14555a74b46248f30282531023e4293f8618f6d09ab7299e4445087abf` |
| [`W313Shard05.lean`](W313Shard05.lean) | `585..701` | `8,212` | `3,206,399` | `148.83s` | `c4796ecea37a19f977ef7b0e67fb7bf0d4a5e01a083948473b051a9b046444a3` |
| [`W313Shard06.lean`](W313Shard06.lean) | `702..818` | `8,212` | `3,194,409` | `153.69s` | `1cc103a6a806b50cdd9fa60c9352c6cb62994006eac84835e2155d1dda88a726` |
| [`W313Shard07.lean`](W313Shard07.lean) | `819..934` | `8,142` | `3,162,527` | `154.26s` | `d47b95beac078767e754c153e1f0004430458936fea6a573b5bdcca47d974f7f` |
| [`W313Shard08.lean`](W313Shard08.lean) | `935..1050` | `8,142` | `3,167,191` | `152.45s` | `ea3ca24e4b175987f8907d919b1e776afed545a357db0329260da50b75cd3942` |
| [`W313Shard09.lean`](W313Shard09.lean) | `1051..1166` | `8,142` | `3,189,708` | `152.74s` | `f7e32180d951291c159cff80a1612143d65fd3bf15217498e8a77b52315c389e` |
| [`W313Shard10.lean`](W313Shard10.lean) | `1167..1282` | `8,142` | `3,178,834` | `152.12s` | `3aeaeff2f0226903b2843674f7954f13d9a1220e6df4fbd3cbade1c5286f5fc6` |
| [`W313Shard11.lean`](W313Shard11.lean) | `1283..1398` | `8,142` | `3,164,157` | `151.85s` | `00429a90b24a504265bcb433d283d79a6e7a309431e1a3bda90ebef0ea370909` |
| [`W313Shard12.lean`](W313Shard12.lean) | `1399..1514` | `8,142` | `3,154,396` | `106.74s` | `a95f90597a0b1377eec2c4b9a314007b59ea2b07bbcc337b757b4e3fb25eae94` |
| [`W313Shard13.lean`](W313Shard13.lean) | `1515..1630` | `8,142` | `3,151,839` | `108.18s` | `472db51f410183a307fecda365b41bde54a8d3f4ae632b21e9d208154b6c6329` |
| [`W313Shard14.lean`](W313Shard14.lean) | `1631..1746` | `8,142` | `3,155,604` | `107.52s` | `60a6bf20d568927969f3b3e13dc47d4b327c70dd062955b0013d1a42b3712997` |
| [`W313Shard15.lean`](W313Shard15.lean) | `1747..1862` | `8,117` | `3,126,051` | `107.21s` | `947e16cbb65a8e9b1fda00e266062623b865accc687ffa57db1e221b14581c06` |
| [`W313Upper.lean`](W313Upper.lean) | `0..1862` | `60` | `1,811` | `0.98s` | `d2ae8598d2c1ecde030e7844000ed5c84cb015c148d354341bb54220d21586b2` |
| [`W313Lower.lean`](W313Lower.lean) | `M=159` | `23` | `625` | `0.93s` | `df245e4b1aeeff54f8ba26e7e507fd5517b40f46d55557502505fbf2ee46e9f6` |
| [`W313Exact.lean`](W313Exact.lean) | `Exact 160 13` | `23` | `593` | `0.89s` | `c3783849a484480d32d97eeb7e323a5fea9e406a556a2a2437f85081b1b34f2d` |
| [`Solution.lean`](Solution.lean) | `W_3_13` | `267` | `11,191` | `6.87s` | `b1e367f925b0fcd4c0c59b8965365fd76d9fb8db596623254063b0492c31c3fd` |
| [`VerifyAxioms.lean`](VerifyAxioms.lean) | `37` decls | `70` | `2,163` | `6.83s` | `df3aff56408f4ec3b17289e6b700aea289eef3788b337ec6d0cf52995a4d1bd8` |
