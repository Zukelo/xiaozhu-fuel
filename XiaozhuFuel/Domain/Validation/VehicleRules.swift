//  VehicleRules.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：检查车辆资料，并在保存或删除后维持恰好一辆默认车。

import Foundation

/// 检查车辆名称、油箱容量和默认标记。
/// - Parameter vehicle: 准备保存的车辆。油箱容量单位 L。
/// - Parameter existing: 保存前的全部车辆，编辑时包含这辆车的旧数据。
/// - Returns: 通过时 vehicle 是去掉空白后的结果。
/// - 副作用：无。
/// - 失败：名称为空、油箱容量非法，或取消唯一默认车时 isRejected 为真。
public func validateVehicle(_ vehicle: Vehicle, among existing: [Vehicle]) -> ValidationOutcome {
    var rejections: [String] = []
    let name = vehicle.name.trimmingCharacters(in: .whitespacesAndNewlines)
    if name.isEmpty || name.count > 30 {
        rejections.append("请填写车辆名称")
    }
    var plate = vehicle.plateNumber?.trimmingCharacters(in: .whitespacesAndNewlines)
    if plate?.isEmpty == true {
        plate = nil
    }
    if let plate, plate.count > 12 {
        rejections.append("车牌过长")
    }
    if let tank = vehicle.tankCapacityLiters {
        if tank <= 0 || tank > 500 || fractionDigits(of: tank) > 2 {
            rejections.append("油箱容量必须大于 0")
        }
    }
    let others = existing.filter { $0.id != vehicle.id }
    let editingOnlyVehicle = others.isEmpty && existing.contains { $0.id == vehicle.id }
    if !vehicle.isDefault && (editingOnlyVehicle || (!others.isEmpty && !others.contains(where: \.isDefault))) {
        rejections.append("需要有一辆默认车辆")
    }
    guard rejections.isEmpty else {
        return ValidationOutcome(isRejected: true, rejections: rejections)
    }
    var normalized = vehicle
    normalized.name = name
    normalized.plateNumber = plate
    return ValidationOutcome(isRejected: false, vehicle: normalized)
}

/// 把车辆放进列表，并保证有车时恰好一辆是默认车。
/// - Returns: 拒绝时返回 nil，原列表不应被替换。
/// - 副作用：无。
/// - 失败：校验不通过时返回 nil。
public func vehiclesAfterSaving(_ vehicle: Vehicle, into existing: [Vehicle]) -> [Vehicle]? {
    let outcome = validateVehicle(vehicle, among: existing)
    guard var saved = outcome.vehicle else { return nil }
    var others = existing.filter { $0.id != saved.id }
    if others.isEmpty {
        saved.isDefault = true
    } else if saved.isDefault {
        others = others.map { item in
            var copy = item
            copy.isDefault = false
            return copy
        }
    }
    return (others + [saved]).sorted { $0.createdAt < $1.createdAt }
}

/// 删除车辆。被删的是默认车且还剩车辆时，创建时间最早的一辆成为默认。
/// - Returns: 删除后的车辆。删到没有车时返回空数组。
/// - 副作用：无。
/// - 失败：标识不存在时返回原列表。
public func vehiclesAfterDeleting(_ id: UUID, from existing: [Vehicle]) -> [Vehicle] {
    guard existing.contains(where: { $0.id == id }) else { return existing }
    let deletedWasDefault = existing.first { $0.id == id }?.isDefault == true
    var remaining = existing.filter { $0.id != id }
    if deletedWasDefault, let earliest = remaining.min(by: { $0.createdAt < $1.createdAt }) {
        remaining = remaining.map { item in
            var copy = item
            copy.isDefault = copy.id == earliest.id
            return copy
        }
    }
    return remaining.sorted { $0.createdAt < $1.createdAt }
}
