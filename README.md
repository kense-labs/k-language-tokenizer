# k-language-tokenizer

K1741 · 令牌化接口 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

Unicode 16 类别驱动的规则分词，按配置合并或拆开连续汉字，附着字母后的组合标记，保留空白、标点和未知符号的 UTF-8 字节区间。最多 1 MiB 和 1024 个片段，调用者保存原文。不含词典、子词训练或完整字簇算法。

## 使用与验证

在消费项目运行 `k add kense-labs/k-language-tokenizer` 和 `k lock`，然后在源码中使用 `import language_tokenizer;`。

[实现](language_tokenizer.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

拉丁字母、汉字、空格、表情、数字、标点与非法字节两两组合，交叉两种汉字策略。对照独立标签表和分段条件检查类别、偏移及失败保留。混合语料、重建与超限见端到端。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
