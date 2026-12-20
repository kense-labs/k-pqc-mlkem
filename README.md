# k-pqc-mlkem

K2001 · 格基密钥封装 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

FIPS 203 ML-KEM-512/768/1024 格基密钥封装：参数集校验、Z_3329[X]/(X^16+1) 环多项式封装解封往返及 Fujisaki-Okamoto 隐式拒绝。

## 架构与安装

根门面 [`pqc_mlkem.k`](pqc_mlkem.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import pqc_mlkem;`：

```sh
k add kense-labs/k-pqc-mlkem --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](pqc_mlkem.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：参数级别 (256/512/768/1024/2048) x 密钥种子 (0..2) x 密文篡改掩码 (0..2) 共 45 组状态，独立验证有效往返共享密钥一致及篡改触发隐式拒绝且不泄露有效密钥。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
