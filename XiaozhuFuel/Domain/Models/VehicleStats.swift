//  VehicleStats.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：装载一辆车在某个日期范围内现算出来的汇总。

import Foundation

/// 统计所覆盖的日期范围。自定义范围包含开始日和结束日。
/// 副作用：无。
/// 失败：开始晚于结束时，计算函数会先交换两端，仍返回该闭区间的结果。
public enum StatsScope: Equatable, Sendable {
    case all
    case month(year: Int, month: Int)
    case year(Int)
    case custom(start: Date, end: Date)
}

/// 一辆车的汇总。最近区间不受 scope 限制，其余数字只统计 scope 内的数据。
/// 油耗单位 L/100km，每公里成本单位元/km，油费单位元。
/// 副作用：无。
/// 失败：没有区间时平均油耗和每公里成本为 nil，油费用 0 表示没有可加的金额。
public struct VehicleStats: Equatable, Sendable {
    public var latestInterval: FuelInterval?
    public var averageLitersPer100km: Decimal?
    public var costPerKm: Decimal?
    public var totalCostYuan: Decimal
    public var missingCostCount: Int
    public var recordCount: Int

    public init(
        latestInterval: FuelInterval?,
        averageLitersPer100km: Decimal?,
        costPerKm: Decimal?,
        totalCostYuan: Decimal,
        missingCostCount: Int,
        recordCount: Int
    ) {
        self.latestInterval = latestInterval
        self.averageLitersPer100km = averageLitersPer100km
        self.costPerKm = costPerKm
        self.totalCostYuan = totalCostYuan
        self.missingCostCount = missingCostCount
        self.recordCount = recordCount
    }
}
