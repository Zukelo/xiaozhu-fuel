# FuelCalculation

这里放加满法纯函数。输入是同一辆车的加油记录，输出是区间、最近油耗、加权平均和按月油费。

不读数据库，不排序以外地修改入参，不把结果存成第二份数据。入口注释写明时间是排序后的 O(n log n)、区间额外空间 O(k)。

对应文档：[docs/fuel-calculation.md](../../../docs/fuel-calculation.md)。测试放在 `XiaozhuFuelTests/FuelCalculationTests`，用例编号与文档一致。
