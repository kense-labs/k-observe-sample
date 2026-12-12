# 有限域契约验证

- 实现提交 `aa775ba61362e6c83235cc586fd7a45f13645bc4`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按 K3s component-base 的 ParentBased 和 OpenTelemetry Go v1.47.0 TraceIDRatioBased 规则，以每百万次为单位决定根追踪采样，子请求沿用父级决定。时间戳队列含在途项共 32 条，分计未采样、拒收、非法和重试，失败保留，关闭后排空。限单线程调用和小写十六进制标识，不生成 ID，不负责传输或尾部采样。
- [独立判据及枚举](model.k) 生成 240 个观察值，期望为真的有 36 个，为假的有 204 个。
- 输入边界为八类 ID、六个采样率与五种父级输入。以四分位边界独立判定，复查计数与失败输出。端到端另测相邻采样率和 8192 次慢接收事件。未穷举所有浮点舍入边界或并行调度。
- 契约文件 SHA-256 为 `73460c6d6960abd5dd61a4355e7eff7d87e69dbf518e036241dbb3bca54ee11a`。

## 结果

```text
states: 479 generated, 240 distinct, 0 left on queue, depth 2
actions (times enabled): Done=239 Evaluate=239
VERDICT: PASS
states: 481 generated, 241 distinct, 0 left on queue, depth 2
actions (times enabled): Done=240 Evaluate=240
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `(x >> 1) < threshold` 改为 `(x >> 1) <= threshold` 后，第 6 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
