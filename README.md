# k-os-info

K1061 · 平台信息 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

以 K 标准库读取系统和架构，调用方请求时才获取并返回主机名。缺失项返回分类错误，失败保留旧快照。只在当前主机做真实采样，其他系统和拒绝路径使用注入输入。

## 使用与验证

在消费项目运行 `k add kense-labs/k-os-info` 和 `k lock`，然后在源码中使用 `import os_info;`。

[实现](os_info.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

4 个系统值、3 个架构值、3 个主机名与两个授权状态共 72 个快照。独立检查错误保留和未请求时不披露主机名。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
