# k-observe-sample

K0829 · 采样规则 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 K3s component-base 的 ParentBased 和 OpenTelemetry Go v1.47.0 TraceIDRatioBased 规则，以每百万次为单位决定根追踪采样，子请求沿用父级决定。时间戳队列含在途项共 32 条，分计未采样、拒收、非法和重试，失败保留，关闭后排空。限单线程调用和小写十六进制标识，不生成 ID，不负责传输或尾部采样。

## 使用与验证

在消费项目运行 `k add kense-labs/k-observe-sample` 和 `k lock`，然后在源码中使用 `import observe_sample;`。

[实现](observe_sample.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

八类 ID、六个采样率与五种父级输入。以四分位边界独立判定，复查计数与失败输出。端到端另测相邻采样率和 8192 次慢接收事件。未穷举所有浮点舍入边界或并行调度。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
