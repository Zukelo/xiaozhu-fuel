# 小诸油耗源码

作者：吊儿郎当

这是 iOS App 的源码根目录。本阶段只有目录说明，没有 Swift 实现，也没有 Xcode 工程。

分层约定：

- `App` 负责启动和四个 Tab 的组装。
- `Features` 只放对应页面。
- `Domain` 放纯模型和纯函数，测试直接调用这里。
- `Data` 只存车辆、加油记录，并导出 CSV。统计不落库。
- `Design` 只负责共用展示。

禁止跨层放错职责：界面文件里不写加满法；持久化文件里不写油耗公式；`Design` 不访问数据库。

实现时同时遵守：

- [.cursor/rules/code-comments.mdc](../.cursor/rules/code-comments.mdc)
- [.cursor/rules/performance.mdc](../.cursor/rules/performance.mdc)

文档索引见 [docs/README.md](../docs/README.md)。
