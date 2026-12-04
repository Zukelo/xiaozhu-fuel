# Stats

这里放统计页：加权平均油耗、每公里成本，以及后续的油耗趋势和油费趋势。

不在视图里对各段油耗做算术平均，不把统计结果写回数据库。页面直接展示 `Domain/FuelCalculation` 的汇总结论，并写出口径原文。

对应文档：[docs/information-architecture.md](../../../docs/information-architecture.md) 的统计页，算法见 [docs/fuel-calculation.md](../../../docs/fuel-calculation.md)。
