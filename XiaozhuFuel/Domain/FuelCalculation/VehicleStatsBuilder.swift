//  VehicleStatsBuilder.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：在已经扫好的区间上按日期范围汇总，不再次扫描全表。

import Foundation

/// 计算一辆车的最近油耗和指定周期内的油费、平均油耗。
/// 时间：区间生成 O(n log n)，随后按记录和区间各走一遍 O(n)。
/// 额外空间：区间数组 O(k)。不修改 records。
/// - Parameter records: 同一辆车的全部记录。周期外的记录仍参与跨周期区间的油量。
/// - Parameter scope: 统计周期。最近油耗不使用它。
/// - Parameter calendar: 用来判断年月和自定义日期的日历。
/// - Returns: 最近区间取全部记录的最后一段。平均油耗只累加终点落在周期内的区间。
/// - 副作用：无。
/// - 失败：没有符合周期的区间时，平均油耗和每公里成本为 nil。
public func makeStats(records: [FuelRecord], scope: StatsScope, calendar: Calendar) -> VehicleStats {
    let intervals = makeIntervals(from: records)
    let scopedRecords = records.filter { date($0.date, isInside: scope, calendar: calendar) }
    let scopedIntervals = intervals.filter { date($0.closingDate, isInside: scope, calendar: calendar) }
    return VehicleStats(
        latestInterval: intervals.last,
        averageLitersPer100km: weightedConsumption(scopedIntervals),
        costPerKm: weightedCost(scopedIntervals),
        totalCostYuan: scopedRecords.reduce(Decimal.zero) { $0 + ($1.totalCostYuan ?? 0) },
        missingCostCount: scopedRecords.filter { $0.totalCostYuan == nil }.count,
        recordCount: scopedRecords.count
    )
}

/// 用总油量除以总里程。区间油耗的算术平均不在这里出现。
private func weightedConsumption(_ intervals: [FuelInterval]) -> Decimal? {
    let distance = intervals.reduce(Decimal.zero) { $0 + $1.distanceKm }
    guard distance > 0 else { return nil }
    let fuel = intervals.reduce(Decimal.zero) { $0 + $1.fuelLiters }
    return fuel / distance * 100
}

/// 只累加金额完整的区间。分母也只用这些区间的里程。
private func weightedCost(_ intervals: [FuelInterval]) -> Decimal? {
    let complete = intervals.filter { $0.totalCostYuan != nil }
    let distance = complete.reduce(Decimal.zero) { $0 + $1.distanceKm }
    guard distance > 0 else { return nil }
    let cost = complete.reduce(Decimal.zero) { $0 + ($1.totalCostYuan ?? 0) }
    return cost / distance
}

private func date(_ value: Date, isInside scope: StatsScope, calendar: Calendar) -> Bool {
    switch scope {
    case .all:
        return true
    case let .month(year, month):
        let parts = calendar.dateComponents([.year, .month], from: value)
        return parts.year == year && parts.month == month
    case let .year(year):
        return calendar.component(.year, from: value) == year
    case let .custom(start, end):
        let lower = calendar.startOfDay(for: min(start, end))
        let upper = calendar.startOfDay(for: max(start, end))
        guard let nextDay = calendar.date(byAdding: .day, value: 1, to: upper) else { return false }
        return value >= lower && value < nextDay
    }
}
