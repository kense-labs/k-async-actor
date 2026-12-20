# k-async-actor

K0158 · 消息驱动实体 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

有界信箱消息驱动实体(Actor)，停止后拒收新消息，满信箱触发背压拒绝，单步调度按 FIFO 消费消息更新内部状态。

## 架构与安装

根门面 [`async_actor.k`](async_actor.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import async_actor;`：

```sh
k add kense-labs/k-async-actor --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](async_actor.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：实体存活/停止状态、信箱容量 1..3 与当前积压消息数组合，验证发送判定与单步消费状态累计。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
