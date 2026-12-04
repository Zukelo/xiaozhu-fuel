//  FuelIntervalBuilder.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：把同一辆车的加油记录扫成加满区间。

import Foundation

/// 从加油记录生成有效加满区间。
/// 时间：复制后按里程排序 O(n log n)，再单遍扫描 O(n)。
/// 额外空间：排序副本 O(n)，区间结果 O(k)。不修改 records，不保存结果。
/// - Parameter records: 同一辆车的记录。未排序也可以。里程单位 km，油量单位 L。
/// - Returns: 按里程从低到高的区间。首笔、没有起点加满、或最后还没再次加满时，不产生对应区间。
/// - 副作用：无。
/// - 失败：里程没有增加的相邻加满会被跳过。混入多辆车时返回值不能当油耗使用，本函数不抛错。
public func makeIntervals(from records: [FuelRecord]) -> [FuelInterval] {
    let sorted = records.sorted { lhs, rhs in
        if lhs.odometerKm == rhs.odometerKm {
            return lhs.date < rhs.date
        }
        return lhs.odometerKm < rhs.odometerKm
    }
    var intervals: [FuelInterval] = []
    intervals.reserveCapacity(sorted.count / 2)
    var lastFullIndex: Int?
    for index in sorted.indices where sorted[index].isFull {
        if let start = lastFullIndex {
            let opening = sorted[start]
            let closing = sorted[index]
            let distance = closing.odometerKm - opening.odometerKm
            if distance > 0 {
                let segment = sorted[(start + 1)...index]
                var fuel = Decimal.zero
                var cost = Decimal.zero
                var costComplete = true
                var included: [UUID] = []
                included.reserveCapacity(segment.count)
                for record in segment {
                    fuel += record.fuelLiters
                    included.append(record.id)
                    if let recordCost = record.totalCostYuan {
                        cost += recordCost
                    } else {
                        costComplete = false
                    }
                }
                intervals.append(FuelInterval(
                    vehicleId: closing.vehicleId,
                    openingRecordId: opening.id,
                    closingRecordId: closing.id,
                    closingDate: closing.date,
                    includedRecordIds: included,
                    distanceKm: distance,
                    fuelLiters: fuel,
                    totalCostYuan: costComplete ? cost : nil,
                    litersPer100km: fuel / distance * 100,
                    costPerKm: costComplete ? cost / distance : nil
                ))
            }
        }
        lastFullIndex = index
    }
    return intervals
}
