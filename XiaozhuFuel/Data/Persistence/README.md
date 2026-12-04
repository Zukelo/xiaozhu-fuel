# Persistence

这里放 SwiftData 模型、容器和车辆、加油记录的增删改查。存车辆和加油记录两样。

不存油耗区间和月度统计。查询结果映射成 `Domain/Models` 再交给计算。删除和默认车辆的业务是否允许，先问 `Domain/Validation`。

对应文档：[docs/data-model.md](../../../docs/data-model.md)。
