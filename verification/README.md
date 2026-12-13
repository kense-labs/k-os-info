# 有限域契约验证

- 实现提交 `94470189806fe82524967f3f7dff45e159664bf0`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为采集主机平台与主机名快照，并新增面向 moby/sys/reexec 的有界命令分发注册表、面向 erikdubbelboer/gspt 的敏感参数脱敏与有界截断进程标题格式化，以及面向 golang.org/x/sys 的 POSIX 信号/错误码/文件权限位校验。
- [独立判据及枚举](model.k) 生成 168 个观察值，期望为真的有 59 个，为假的有 109 个。
- 输入边界为保留原 72 项平台信息快照判据，新增 32 项 reexec 注册分发判据、32 项进程标题敏感参数脱敏与截断判据及 32 项 POSIX 信号与权限位校验判据，共 168 项。
- 契约文件 SHA-256 为 `cf77c3bea0f2eece67f239b33aa32710779bd25ed111b5d4b28baf2e506a2732`。

## 结果

```text
states: 335 generated, 168 distinct, 0 left on queue, depth 2
actions (times enabled): Done=167 Evaluate=167
VERDICT: PASS
states: 337 generated, 169 distinct, 0 left on queue, depth 2
actions (times enabled): Done=168 Evaluate=168
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `            if is_secret_flag(k) { tmp.append(k); tmp.append("=[REDACTED]"); continue; }` 改为 `            if false && is_secret_flag(k) { tmp.append(k); tmp.append("=[REDACTED]"); continue; }` 后，第 108 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
