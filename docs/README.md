# 文档

作者：吊儿郎当

这里是实现前的依据。口径以这些文件为准；目录 README 只说明代码该放哪，不另写一套规则。

| 文件 | 何时阅读 |
| --- | --- |
| [requirements.md](requirements.md) | 确认这一版做什么、不做什么 |
| [data-model.md](data-model.md) | 增加字段、写 SwiftData 或 CSV 之前 |
| [fuel-calculation.md](fuel-calculation.md) | 写油耗函数和 `FuelCalculationTests` 之前 |
| [validation.md](validation.md) | 写保存前检查和 `ValidationTests` 之前 |
| [information-architecture.md](information-architecture.md) | 做页面和空状态之前 |
| [research.md](research.md) | 做用户访谈时。里面的画像是假设，不是调研结论 |
| [release-process.md](release-process.md) | 开分支、打标签、发布或热修复之前 |

计算和校验互相引用：能不能保存看校验文档，保存之后如何出数看计算文档。
