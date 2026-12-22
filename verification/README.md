# 有限域契约验证

- 实现提交 `a6eae231a9cb87ce7e3f2843e22b1bb9b6ac4ef2`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为Multihash 自描述摘要解析器，解码无符号 LEB128 算法码与长度并校验摘要载荷精确匹配无截断无冗余尾字节。
- [独立判据及枚举](model.k) 生成 29 个观察值，期望为真的有 5 个，为假的有 24 个。
- 输入边界为构造合法 sha2-256(0x12)/blake3(0x1e) 帧与截断、尾冗余字节、未知码样本，验证严格成帧边界。
- 契约文件 SHA-256 为 `4e795f68d9006f3b3d284a1dbc846f3f56ed5005864a1a25f7a91d50cbcecdff`。

## 结果

```text
states: 57 generated, 29 distinct, 0 left on queue, depth 2
actions (times enabled): Done=28 Evaluate=28
VERDICT: PASS
states: 59 generated, 30 distinct, 0 left on queue, depth 2
actions (times enabled): Done=29 Evaluate=29
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if rem != dlen` 改为 `if rem < dlen` 后，第 28 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
