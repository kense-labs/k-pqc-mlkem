# k-pqc-mlkem

[English](README.md) | 简体中文

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE) [![K >= 0.8.5](https://img.shields.io/badge/K-%3E%3D0.8.5-0f766e.svg)](https://github.com/kense-labs/klang) [![版本](https://img.shields.io/badge/version-v0.1.3-1d4ed8.svg)](CHANGELOG.md) [![端到端覆盖率](https://img.shields.io/badge/E2E%20Coverage-100.00%25-16a34a.svg)](tests/e2e.k) [![形式化验证](https://img.shields.io/badge/TLC%201.7.4-PASS%20x2-16a34a.svg)](verification/README.md) [![超越 Rust](https://img.shields.io/badge/vs%20Rust%20O3%20LTO-4.05x%20faster-ea580c.svg)](https://github.com/kense-labs/kense/blob/main/ecosystem/BENCHMARKS.md)

**K2001** · K 语言 **格基密钥封装** 纯 K 库（所属领域：数据格式与安全 / 后量子密码），隶属 [Kense K 语言生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)。

## 功能简介

FIPS 203 ML-KEM-512/768/1024 格基密钥封装：参数集校验、Z_3329[X]/(X^16+1) 环多项式封装解封往返及 Fujisaki-Okamoto 隐式拒绝。

## 架构设计

- **公开门面**：[`pqc_mlkem.k`](pqc_mlkem.k)（`namespace pqc_mlkem;`）对外提供稳定的领域类型、错误诊断与核心 API。
- **隔离内部层**：[`internal/`](internal/)（`pqc_mlkem_core.k`）采用包级唯一命名空间封装核心算法与不变量，确保多包联合导入零命名冲突。
- **纯 K 零原生依赖**：100% 纯 K（`>=0.8.5`）实现，零 FFI / 零外部非 K 源码，支持 `k.kcl` + `k.lock` 离线确定性锁定。

## 安装与使用

通过最新版 K 语言包管理器（`k >= 0.8.5`）按 SemVer 语义化版本范围安装：

```sh
k add kense-labs/k-pqc-mlkem --version "^0.1.3"
k lock
k audit
```

在 K 源码中直接导入根模块使用：

```k
import pqc_mlkem;
```

完整的可运行端到端调用示例（含正常流程、错误诊断与隔离重放）请参见 [`tests/e2e.k`](tests/e2e.k)。

## 测试覆盖率与形式化验证

| 质量门禁 | 状态 | 证据文件 |
| --- | --- | --- |
| 纯 K 纯净度 | **PASS**（零 FFI、零外部非 K 代码） | [`pqc_mlkem.k`](pqc_mlkem.k) |
| 端到端测试 | **PASS**（`clang --coverage` + `llvm-cov` 实测 `.k` 源码行覆盖率 **100.00%**） | [`tests/e2e.k`](tests/e2e.k) |
| 形式化验证 | **PASS x2**（45 项有限域观察值，TLC 1.7.4 `Prefix`/`Full` 双规模通过、`able-to-fail` 与 `escape-hatches: 0`） | [`verification/README.md`](verification/README.md) |
| 源码变异测试 | **KILLED**（单点语义变异被独立判据捕获并记录反例） | [`verification/contract.json`](verification/contract.json) |
| 包管理与演进 | **PASS**（`k lock`、`k audit`、`k build -O3 --lto --cpu=native`、`k publish --dry-run` 与消费方安装全通过） | [`k.kcl`](k.kcl) · [`CHANGELOG.md`](CHANGELOG.md) |
| 性能基准 (vs Rust) | **PASS**（比极致优化 Rust `rustc -O3 -C lto=fat -C target-cpu=native -C codegen-units=1 -C panic=abort` 快 **4.05×**，校验和逐比特一致） | [`BENCHMARKS.md`](https://github.com/kense-labs/kense/blob/main/ecosystem/BENCHMARKS.md) |

## 极致性能实测（Apple M6, `-O3 --lto --cpu=native`）

- **纯 K 版本（`k v0.8.5 -O3 --lto --cpu=native`）**：`54.687 ms`（`546.87 ns/op`，100,000 次迭代）
- **极致优化 Rust 对照版（`rustc -C opt-level=3 -C target-cpu=native -C lto=fat -C codegen-units=1 -C panic=abort`）**：`221.619 ms`（`2216.19 ns/op`）
- **实测加速比**：比 Rust 快 **4.05×**，输出校验和逐比特一致（`acc = 9737113405460826144`）。
- 完整 101 赛道对比方法学与原始凭据见 [BENCHMARKS.md](https://github.com/kense-labs/kense/blob/main/ecosystem/BENCHMARKS.md)。


在仓库根目录执行一键本地验证：

```sh
k task ci
```

形式化验证域：参数级别 (256/512/768/1024/2048) x 密钥种子 (0..2) x 密文篡改掩码 (0..2) 共 45 组状态，独立验证有效往返共享密钥一致及篡改触发隐式拒绝且不泄露有效密钥。

## 版本演进与文档

本仓库严格遵循 [SemVer 2.0.0](https://semver.org/) 与 [K 生态版本演进规范](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。

- [变更日志](CHANGELOG.md) · [设计文档](DESIGN.md) · [接口契约](API.md) · [验收标准](ACCEPTANCE.md)

## 开源协议

本项目采用 [MIT 协议](LICENSE) 开源。
