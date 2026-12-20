# k-observe-sample

K0829 · 采样规则 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 K3s component-base 的 ParentBased 和 OpenTelemetry Go v1.47.0 TraceIDRatioBased 规则，以每百万次为单位决定根追踪采样，子请求沿用父级决定。时间戳队列含在途项共 32 条，分计未采样、拒收、非法和重试，失败保留，关闭后排空。限单线程调用和小写十六进制标识，不生成 ID，不负责传输或尾部采样。

## 架构与安装

公开接口与实现位于 [`observe_sample.k`](observe_sample.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import observe_sample;`：

```sh
k add kense-labs/k-observe-sample --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](observe_sample.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：八类 ID、六个采样率与五种父级输入。以四分位边界独立判定，复查计数与失败输出。端到端另测相邻采样率和 8192 次慢接收事件。未穷举所有浮点舍入边界或并行调度。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
