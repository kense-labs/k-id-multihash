# 自描述摘要接口草案

建议导入名为 `id_multihash`。以下为讨论用伪签名，未承诺 K ABI。

```text
parse_digest(raw: const u8[:], out: Multihash&) -> i64
encode_digest(code: i64, digest: const u8[:], out: u8[>..]&) -> i64
is_valid(raw: const u8[:]) -> bool
digest_slice(raw: const u8[:], mh: Multihash) -> const u8[:]
multihash_eq(a: const u8[:], b: const u8[:]) -> bool
code_name(code: i64) -> const u8[:]
expected_digest_len(code: i64) -> i64
multihash_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 标识参数与数据源，首个夹具使用「为自描述摘要构造最小有效标识参数与数据源，调用 parse_digest。对照组覆盖固定输入和两种数据长度」 |
| 成功 | 返回标识或采样结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。熵源或输入不足时不返回伪造结果 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
