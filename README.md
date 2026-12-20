# k-db-opensearch

K0643 · 搜索集群接口 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

OpenSearch 索引检索与分页窗口校验，按分值阈值过滤命中并限制 from+size<=max_window，异常保留 request_id。

## 架构与安装

根门面 [`db_opensearch.k`](db_opensearch.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import db_opensearch;`：

```sh
k add kense-labs/k-db-opensearch --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](db_opensearch.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：from 0..3、size 0..3、min_score 1..2 与 4 文档索引共 48 组分页查询。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
