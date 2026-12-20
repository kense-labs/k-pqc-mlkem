# 有限域契约验证

- 实现提交 `fad49e57dcfe9304b221e890d2689a459d975c7c`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为FIPS 203 ML-KEM-512/768/1024 格基密钥封装：参数集校验、Z_3329[X]/(X^16+1) 环多项式封装解封往返及 Fujisaki-Okamoto 隐式拒绝。
- [独立判据及枚举](model.k) 生成 45 个观察值，期望为真的有 9 个，为假的有 36 个。
- 输入边界为参数级别 (256/512/768/1024/2048) x 密钥种子 (0..2) x 密文篡改掩码 (0..2) 共 45 组状态，独立验证有效往返共享密钥一致及篡改触发隐式拒绝且不泄露有效密钥。
- 契约文件 SHA-256 为 `c545810cf9eb3e9c68d79aca48702ee198035d6f1ab521f6d01acada6eb99a60`。

## 结果

```text
states: 89 generated, 45 distinct, 0 left on queue, depth 2
actions (times enabled): Done=44 Evaluate=44
VERDICT: PASS
states: 91 generated, 46 distinct, 0 left on queue, depth 2
actions (times enabled): Done=45 Evaluate=45
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if !ct_match {` 改为 `    if ct_match {` 后，第 9 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
