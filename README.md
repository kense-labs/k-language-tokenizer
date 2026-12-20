# k-language-tokenizer

K1741 · 令牌化接口 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

Unicode 16 类别驱动的规则分词，按配置合并或拆开连续汉字，附着字母后的组合标记，保留空白、标点和未知符号的 UTF-8 字节区间。最多 1 MiB 和 1024 个片段，调用者保存原文。不含词典、子词训练或完整字簇算法。

## 架构与安装

根门面 [`language_tokenizer.k`](language_tokenizer.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import language_tokenizer;`：

```sh
k add kense-labs/k-language-tokenizer --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](language_tokenizer.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：拉丁字母、汉字、空格、表情、数字、标点与非法字节两两组合，交叉两种汉字策略。对照独立标签表和分段条件检查类别、偏移及失败保留。混合语料、重建与超限见端到端。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
