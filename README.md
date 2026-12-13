# k-os-info

K1061 · 平台信息 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

采集主机平台与主机名快照，并新增面向 moby/sys/reexec 的有界命令分发注册表、面向 erikdubbelboer/gspt 的敏感参数脱敏与有界截断进程标题格式化，以及面向 golang.org/x/sys 的 POSIX 信号/错误码/文件权限位校验。

## 使用与验证

在消费项目运行 `k add kense-labs/k-os-info` 和 `k lock`，然后在源码中使用 `import os_info;`。

[实现](os_info.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

保留原 72 项平台信息快照判据，新增 32 项 reexec 注册分发判据、32 项进程标题敏感参数脱敏与截断判据及 32 项 POSIX 信号与权限位校验判据，共 168 项。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
