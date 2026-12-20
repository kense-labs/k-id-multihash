# k-id-multihash

K0191 · 自描述摘要 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

Multihash 自描述摘要解析器，解码无符号 LEB128 算法码与长度并校验摘要载荷精确匹配无截断无冗余尾字节。

## 架构与安装

根门面 [`id_multihash.k`](id_multihash.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import id_multihash;`：

```sh
k add kense-labs/k-id-multihash --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](id_multihash.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：构造合法 sha2-256(0x12)/blake3(0x1e) 帧与截断、尾冗余字节、未知码样本，验证严格成帧边界。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
