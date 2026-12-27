# 纯内核 `NegRupV3` 引擎：混合范德瓦尔登数 $W(3,13)=160$ 的 Lean 4.36.0 形式化证明 / Pure-Kernel `NegRupV3` Proof of $W(3,13)=160$ in Lean 4.36.0

本仓库基于第三代**零 Mathlib 纯 `Init` 构造性紧凑即时掩码回放机** [`NegRupEngineV3.lean`](NegRupEngineV3.lean)，在**零外部预言机、零 `native_decide` / `bv_decide`、默认 `maxHeartbeats`、零 `set_option`、仅标准公理**的前提下，以 `decide +kernel` 无条件形式化证明了精确混合范德瓦尔登数（OEIS [A007783](https://oeis.org/A007783)，Ben Green #14）：

$$\texttt{Green14.W\_3\_13} : \texttt{Green14.W 3 13 = 160}$$

与 `google-deepmind/formal-conjectures`（[`FormalConjectures/GreensOpenProblems/14.lean`](https://github.com/google-deepmind/formal-conjectures/blob/main/FormalConjectures/GreensOpenProblems/14.lean) 第 216 行）定义与陈述逐字节一致。

- **纯 `Init` 核心定理 [`NegRupV3.X13`](W313Exact.lean)（`NegRupV3.Exact 160 13`）**：零 Mathlib 依赖，**唯一公理仅为 `[propext]`**；涵盖全部 `7,629,208` 条 24-bit 紧凑指令（`1,863` 块、`1,648,371` 个叶冲突）与 `159` 点显式下界见证（`29` 个红点位掩码 `R13`）。
- **16 路零依赖并行分片架构**：[`W313Shard00.lean`](W313Shard00.lean)–[`W313Shard15.lean`](W313Shard15.lean)（每片 `116–117` 块、`≤ 8,212` 行、`3.13–3.25 MB`），各片仅导入 `NegRupEngineV3` 与 17 个边界状态 [`W313States.lean`](W313States.lean)，实现**无串行依赖链的 100% 并行内核编译**；每片公开 `.olean` 接口仅 `4,024` 字节，[`W313Upper.lean`](W313Upper.lean) 汇编耗时不足 `1` 秒。
- **最小 Mathlib 桥接 [`Solution.lean`](Solution.lean)**：仅导入 5 个基础 Mathlib 模块，由 `NegRupV3.X13` 直接导出 `Green14.W_3_13`（依赖 `[propext, Classical.choice, Quot.sound]`），无需 Hales–Jewett 定理（上界反驳直接给出非空性见证）。

This repository gives an unconditional, pure-kernel **Lean 4.36.0** proof of the exact off-diagonal van der Waerden number **`Green14.W 3 13 = 160`** matching `FormalConjectures/GreensOpenProblems/14.lean` verbatim (`decide +kernel`, default heartbeats, zero `sorry`, zero `native_decide`, zero `set_option`, standard axioms only). Its zero-Mathlib constructive replay engine (`NegRupEngineV3`) certifies all `7,629,208` packed 24-bit instructions (`1,863` blocks across `16` dependency-free parallel shards, `≤ 3.25 MB` each) together with the 29-red-vertex lower witness on `{0, ..., 158}`, yielding `NegRupV3.X13 : NegRupV3.Exact 160 13` with **`[propext]` as its sole axiom**, then bridging cleanly to `Green14.W_3_13` in `Solution.lean`.

[Palomar 挑战接口](Challenge.lean) · [Palomar 证明导出](Solution.lean) · [纯 `Init` V3 引擎](NegRupEngineV3.lean) · [17 边界状态](W313States.lean) · [上界汇编](W313Upper.lean) · [下界见证](W313Lower.lean) · [纯 `Init` 精确值](W313Exact.lean) · [全量公理审计](VerifyAxioms.lean) · [先例对照](PRIORITY.md) · [复现与核验](VERIFICATION.md)

---

## 核心指标 / Certificate & architecture summary

| 项目 / Metric | 数值 / Value |
| --- | --- |
| **目标陈述 / Target** | `Green14.W_3_13 : Green14.W 3 13 = 160` (`FormalConjectures/GreensOpenProblems/14.lean:216`) |
| **纯 `Init` 核心定理** | `NegRupV3.X13 : NegRupV3.Exact 160 13`（唯一公理 `[propext]`） |
| **V3 紧凑指令总数** | **`7,629,208`** 条 24-bit 指令（每 32 条打包为 1 个 `Nat`，分 `1,863` 个 4,096 指令块） |
| **指令构成 / Census** | 强迫红点与即时 3-AP 闭包 `4,334,215` · 蓝 13-AP 冲突 `1,648,299` · 红蓝碰撞 `72` · 普通二分 `1,644,874` · 构造性回文镜像三分 `1,748` |
| **搜索树校验恒等式** | 叶子数 $L = 1 + B + 2M = 1 + 1{,}644{,}874 + 2 \times 1{,}748 = 1{,}648{,}371$；最大栈深 `26` |
| **并行分片结构** | `16` 片零依赖纯 `Init` 模块（`W313Shard00..15`，每片 `116–117` 块、`8,117–8,212` 行、`3.13–3.25 MB`） |
| **下界见证 (`M = 159`)** | `R13 = 0x5012080040a0841011a0012040020b0440808214`（`29` 个红点，`0` 处红 3-AP / 蓝 13-AP） |

---

## `NegRupV3` 引擎与并行分片设计 / Engine & parallel shard design

1. **直接 `Nat` 原语与 24-bit 打包指令**：[`NegRupEngineV3.lean`](NegRupEngineV3.lean) 摒弃重载算子与 `UInt64` 商类型开销，直接使用 `Nat.land` / `Nat.lor` / `Nat.shiftLeft` / `Nat.shiftRight` / `Nat.beq` / `Nat.ble` 和特化递归子 `Nat.rec` / `List.rec`，将 32 条 24-bit 指令打包入单个 `Nat`（低 5 位为块内长度减一），并通过几何级数除商公式 $M(a,d,k) = \frac{2^{kd}-1}{2^d-1} \cdot 2^a$ 一步生成 $k$-AP 位掩码。
2. **纯 `[propext]` 构造性健全性**：自证位运算规格、几何级数掩码定理、3-AP 即时闭包定理与对称不变式 $\operatorname{Sat}(s) = \exists f,\ \operatorname{World}(s,f) \land (s.\mathrm{sym} \to \operatorname{World}(s,\operatorname{flip}(f)))$，使 `NegRupV3` 全引擎与 16 片证书均不依赖 `Quot.sound` 或 `Classical.choice`。
3. **无线性依赖链的 16 路并行分片**：[`W313States.lean`](W313States.lean) 仅导出 17 个分片间边界栈状态 `b00..b16`；第 `i` 片 [`W313ShardXX.lean`](W313Shard00.lean) 将片内约 116 个中间状态与块检验保留为 `private`，仅公开组合定理 `shard_XX : Reach 160 13 bXX → Reach 160 13 bYY`。16 片可完全并行构建，且汇编模块 [`W313Upper.lean`](W313Upper.lean) 只需线性复合 16 条定理即可在 1 秒内导出 `Reach 160 13 []`。

完整复现命令、C++17 证明流摘要、24 文件 SHA-256、6 进程并行构建耗时、24+3 静态守卫、`#print axioms` 清单与本地 `Lean.Kernel.isDefEq` Comparator 结果见 [VERIFICATION.md](VERIFICATION.md)；经典数学与 Lean 4 先例对照见 [PRIORITY.md](PRIORITY.md)。

---

## 贡献与许可证 / Attribution and license

- **维护者 / Maintainer**: `Helton091` (`OurGoldbachProofs`)
- **许可证**：**Apache License 2.0**（[`LICENSE`](LICENSE)）。`Set.IsAPOfLengthWith`、`Set.IsAPOfLength`、`Green14.mixedMonoAPGuaranteeSet`、`Green14.W` 与 `Green14.W_3_13` 声明适配自 `google-deepmind/formal-conjectures`（Apache-2.0）。
