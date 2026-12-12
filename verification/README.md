# 有限域契约验证

- 实现提交 `a8143e3673ab7a508e0e7f5038038e5a48e1393d`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为以 K 标准库读取系统和架构，调用方请求时才获取并返回主机名。缺失项返回分类错误，失败保留旧快照。只在当前主机做真实采样，其他系统和拒绝路径使用注入输入。
- [独立判据及枚举](model.k) 生成 72 个观察值，期望为真的有 30 个，为假的有 42 个。
- 输入边界为4 个系统值、3 个架构值、3 个主机名与两个授权状态共 72 个快照。独立检查错误保留和未请求时不披露主机名。
- 契约文件 SHA-256 为 `3fb5360bacfd7214af6b5b1d17fde4f5cac7024cbef7c1f42bf85303aeb0076c`。

## 结果

```text
states: 143 generated, 72 distinct, 0 left on queue, depth 2
actions (times enabled): Done=71 Evaluate=71
VERDICT: PASS
states: 145 generated, 73 distinct, 0 left on queue, depth 2
actions (times enabled): Done=72 Evaluate=72
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if include_host { host } else` 改为 `if !include_host { host } else` 后，第 26 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
