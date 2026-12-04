# ValidationTests

这里按 [docs/validation.md](../../docs/validation.md) 写保存前检查：缺字段、里程空档、单价与总价相差超过 0.05 元时拒绝；超油箱和异常油耗只产生提示。

不计算区间油耗的数值是否正确，那组断言在 `FuelCalculationTests`。
