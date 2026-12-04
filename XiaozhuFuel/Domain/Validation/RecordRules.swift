//  RecordRules.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：检查一条加油记录能否保存，并反算缺失的单价或总价。

import Foundation

private let moneyTolerance = Decimal(sign: .plus, exponent: -2, significand: 5)
private let maxOdometer = Decimal(10_000_000)
private let maxVolume = Decimal(sign: .plus, exponent: -2, significand: 99999)

/// 检查加油记录，并在只填了一个价格时反算另一个。
/// 油耗异常、超油箱、未来日期和日期里程顺序不一致时仍可保存，只放入 warnings。
/// - Parameter input: 表单输入。里程 km，油量 L，价格为元。
/// - Parameter existing: 这辆车已有的记录。编辑时包含被编辑的那条。
/// - Parameter vehicle: 记录所属车辆。为空表示没有选车。
/// - Parameter now: 用来判断日期是否晚于当前时间。
/// - Returns: 通过时 record 带有反算后的价格。油量警告灯原样保存。
/// - 副作用：无。不修改 existing。
/// - 失败：缺字段、里程位置不对或单价总价超出 0.05 元时 isRejected 为真，record 为 nil。
public func validateRecord(
    _ input: RecordInput,
    existing: [FuelRecord],
    vehicle: Vehicle?,
    now: Date
) -> ValidationOutcome {
    var rejections: [String] = []
    guard let vehicle else {
        return ValidationOutcome(isRejected: true, rejections: ["请选择车辆"])
    }
    if input.vehicleId != vehicle.id {
        rejections.append("请选择车辆")
    }

    let odometer = input.odometerKm
    if odometer == nil || odometer! <= 0 {
        rejections.append("里程必须大于 0")
    } else if odometer! >= maxOdometer || fractionDigits(of: odometer!) > 1 {
        rejections.append("里程超出可记录范围")
    }

    let volume = input.fuelLiters
    if volume == nil || volume! <= 0 || volume! > maxVolume || fractionDigits(of: volume!) > 2 {
        rejections.append("请填写加油量")
    }

    let prices = resolvedPrices(unit: input.unitPriceYuan, total: input.totalCostYuan, volume: volume)
    rejections.append(contentsOf: prices.rejections)

    if let km = odometer, km > 0 {
        rejections.append(contentsOf: odometerRejections(km: km, input: input, existing: existing))
    }

    let station = trimmed(input.station, limit: 50)
    let note = trimmed(input.note, limit: 200)
    if station.tooLong { rejections.append("加油站名称过长") }
    if note.tooLong { rejections.append("备注过长") }

    guard rejections.isEmpty, let km = odometer, let liters = volume else {
        return ValidationOutcome(isRejected: true, rejections: rejections)
    }

    let record = FuelRecord(
        id: input.id ?? UUID(),
        vehicleId: vehicle.id,
        date: input.date,
        odometerKm: km,
        fuelLiters: liters,
        unitPriceYuan: prices.unit,
        totalCostYuan: prices.total,
        isFull: input.isFull,
        fuelWarningLightOn: input.fuelWarningLightOn,
        fuelType: input.fuelType,
        station: station.value,
        note: note.value,
        createdAt: existing.first { $0.id == input.id }?.createdAt ?? now,
        updatedAt: now
    )
    var warnings: [String] = []
    if let tank = vehicle.tankCapacityLiters, liters > tank {
        warnings.append("加油量大于油箱容量")
    }
    if input.date > now {
        warnings.append("日期晚于当前时间")
    }
    if datesDisagree(record: record, existing: existing) {
        warnings.append("日期顺序和里程顺序不一致")
    }
    if consumptionIsAbnormal(record, existing: existing) {
        warnings.append("这次区间油耗异常")
    }
    return ValidationOutcome(isRejected: false, warnings: warnings, record: record)
}

private struct ResolvedPrice {
    var unit: Decimal?
    var total: Decimal?
    var rejections: [String]
}

private func resolvedPrices(unit: Decimal?, total: Decimal?, volume: Decimal?) -> ResolvedPrice {
    guard let volume, volume > 0 else {
        return ResolvedPrice(unit: unit, total: total, rejections: [])
    }
    switch (unit, total) {
    case let (unit?, total?):
        if fractionDigits(of: unit) > 2 || fractionDigits(of: total) > 2 {
            return ResolvedPrice(unit: nil, total: nil, rejections: ["单价和总价对不上"])
        }
        let difference = abs(unit * volume - total)
        if difference > moneyTolerance {
            return ResolvedPrice(unit: nil, total: nil, rejections: ["单价和总价对不上"])
        }
        return ResolvedPrice(unit: unit, total: total, rejections: [])
    case let (unit?, nil):
        guard unit > 0, fractionDigits(of: unit) <= 2 else {
            return ResolvedPrice(unit: nil, total: nil, rejections: ["单价和总价对不上"])
        }
        return ResolvedPrice(unit: unit, total: roundedDecimal(unit * volume, scale: 2), rejections: [])
    case let (nil, total?):
        guard total > 0 else {
            return ResolvedPrice(unit: nil, total: nil, rejections: ["单价和总价对不上"])
        }
        return ResolvedPrice(unit: total / volume, total: total, rejections: [])
    case (nil, nil):
        return ResolvedPrice(unit: nil, total: nil, rejections: [])
    }
}

private func odometerRejections(km: Decimal, input: RecordInput, existing: [FuelRecord]) -> [String] {
    if let editing = existing.first(where: { $0.id == input.id }) {
        let sorted = existing.sorted { $0.odometerKm < $1.odometerKm }
        guard let index = sorted.firstIndex(where: { $0.id == editing.id }) else { return [] }
        if index > 0 {
            let previous = sorted[index - 1].odometerKm
            if km == previous { return ["这条里程已经有记录"] }
            if km < previous { return ["里程必须大于上一条"] }
        }
        if index + 1 < sorted.count {
            let next = sorted[index + 1].odometerKm
            if km == next { return ["这条里程已经有记录"] }
            if km > next { return ["里程必须大于上一条"] }
        }
        return []
    }
    if existing.contains(where: { $0.odometerKm == km }) {
        return ["这条里程已经有记录"]
    }
    if let minimum = existing.map(\.odometerKm).min(), km < minimum {
        return ["里程必须大于上一条"]
    }
    return []
}

private func datesDisagree(record: FuelRecord, existing: [FuelRecord]) -> Bool {
    let others = existing.filter { $0.id != record.id }
    let previous = others.filter { $0.odometerKm < record.odometerKm }.max { $0.odometerKm < $1.odometerKm }
    let next = others.filter { $0.odometerKm > record.odometerKm }.min { $0.odometerKm < $1.odometerKm }
    if let previous, previous.date > record.date { return true }
    if let next, next.date < record.date { return true }
    return false
}

private func consumptionIsAbnormal(_ record: FuelRecord, existing: [FuelRecord]) -> Bool {
    let others = existing.filter { $0.id != record.id }
    let intervals = makeIntervals(from: others + [record])
    return intervals.contains { interval in
        let touchesRecord = interval.closingRecordId == record.id || interval.includedRecordIds.contains(record.id)
        return touchesRecord && (interval.litersPer100km > 30 || interval.litersPer100km < 2)
    }
}

private func trimmed(_ text: String?, limit: Int) -> (value: String?, tooLong: Bool) {
    let value = text?.trimmingCharacters(in: .whitespacesAndNewlines)
    if value?.isEmpty != false {
        return (nil, false)
    }
    return (value, (value?.count ?? 0) > limit)
}

private func abs(_ value: Decimal) -> Decimal {
    value < 0 ? -value : value
}
