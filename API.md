# 平台信息接口草案

建议导入名为 `os_info`。以下为讨论用伪签名，未承诺 K ABI。

```text
platform_info(input, options) -> Result
info_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 平台上下文与请求，首个夹具使用「为平台信息构造最小有效平台上下文与请求，调用 platform_info。对照组覆盖有权限和无权限的本地样例」 |
| 成功 | 返回系统能力快照，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。缺少系统服务时明确报告不可用 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

## 进程重执行分发、进程标题脱敏与 POSIX 系统常量（moby/sys/reexec、gspt、golang.org/x/sys）

- `reexec_register`、`reexec_lookup`（`moby/sys/reexec`）：有界 32 槽子命令注册与按 `argv[0]` 基名分发，拒绝重名注册与含路径分隔符的非法命令名。
- `proctitle_redact(argv, max_len, out)`（`erikdubbelboer/gspt`）：格式化并截断进程标题，对 `--token`/`-t`/`--agent-token`/`--datastore-endpoint`/`--etcd-s3-secret-key`/`--etcd-s3-access-key` 的等号与分参数形式强制脱敏为 `[REDACTED]`。
- `posix_signal_num`、`posix_errno_name`、`posix_mode_safe(mode, require_private)`（`golang.org/x/sys`）：POSIX 信号/错误码映射与权限掩码安全检查（拒绝全局可写，私有模式强制清空组/其他权限位）。
