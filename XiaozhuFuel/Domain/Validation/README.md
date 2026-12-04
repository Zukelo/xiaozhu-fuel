# Validation

这里放车辆和加油记录的保存前检查：必填、里程空档、单价与总价、只提示不拦截的异常。

不计算百公里油耗。油耗高低的提示可以使用已经算好的区间，但公式仍在 `FuelCalculation`。

对应文档：[docs/validation.md](../../../docs/validation.md)。测试放在 `XiaozhuFuelTests/ValidationTests`。
