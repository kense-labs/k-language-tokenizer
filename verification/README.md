# 有限域契约验证

- 实现提交 `688bda9e04cd98ffe79078d52677d30213ca913e`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为Unicode 16 类别驱动的规则分词，按配置合并或拆开连续汉字，附着字母后的组合标记，保留空白、标点和未知符号的 UTF-8 字节区间。最多 1 MiB 和 1024 个片段，调用者保存原文。不含词典、子词训练或完整字簇算法。
- [独立判据及枚举](model.k) 生成 98 个观察值，期望为真的有 72 个，为假的有 26 个。
- 输入边界为拉丁字母、汉字、空格、表情、数字、标点与非法字节两两组合，交叉两种汉字策略。对照独立标签表和分段条件检查类别、偏移及失败保留。混合语料、重建与超限见端到端。
- 契约文件 SHA-256 为 `635b07fb315902e29c6419dafb828dda8fed457550f796d312894508cd5b3997`。

## 结果

```text
states: 195 generated, 98 distinct, 0 left on queue, depth 2
actions (times enabled): Done=97 Evaluate=97
VERDICT: PASS
states: 197 generated, 99 distinct, 0 left on queue, depth 2
actions (times enabled): Done=98 Evaluate=98
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `kind == 3 && !split_han` 改为 `kind == 3 && split_han` 后，第 16 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
