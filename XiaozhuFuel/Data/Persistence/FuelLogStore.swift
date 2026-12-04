//  FuelLogStore.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：把界面上的保存动作交给校验，再写入 SwiftData。统计仍由记录现算。

import Foundation
import SwiftData
import XiaozhuFuelDomain

/// 界面使用的本地数据入口。
/// 读取时把整库映射成领域模型一次。录入过程中的按键不触发这次映射。
/// 副作用：保存和删除会写本地库。
/// 失败：校验拒绝时不写库，并把拒绝原因返回给界面。
@Observable
final class FuelLogStore {
    private let context: ModelContext
    private(set) var vehicles: [Vehicle] = []
    private(set) var records: [FuelRecord] = []
    var selectedVehicleID: UUID? {
        didSet {
            UserDefaults.standard.set(selectedVehicleID?.uuidString, forKey: Self.selectionKey)
        }
    }

    init(context: ModelContext) {
        self.context = context
        if let stored = UserDefaults.standard.string(forKey: Self.selectionKey) {
            selectedVehicleID = UUID(uuidString: stored)
        }
        reload()
    }

    /// 当前选中的车。没有选中或选中项已删除时，回到默认车。
    var selectedVehicle: Vehicle? {
        vehicles.first { $0.id == selectedVehicleID } ?? vehicles.first { $0.isDefault } ?? vehicles.first
    }

    /// 某一辆车的记录，按日期倒序，同一天再按里程倒序。
    func records(for vehicleID: UUID) -> [FuelRecord] {
        records
            .filter { $0.vehicleId == vehicleID }
            .sorted { lhs, rhs in
                if lhs.date == rhs.date {
                    return lhs.odometerKm > rhs.odometerKm
                }
                return lhs.date > rhs.date
            }
    }

    /// 保存车辆。默认标记的调整按领域规则同时写回其他车辆。
    @discardableResult
    func save(vehicle: Vehicle) -> ValidationOutcome {
        guard let saved = vehiclesAfterSaving(vehicle, into: vehicles) else {
            return validateVehicle(vehicle, among: vehicles)
        }
        for item in saved {
            upsert(item)
        }
        persist()
        selectedVehicleID = saved.first { $0.id == vehicle.id }?.id ?? selectedVehicleID
        return ValidationOutcome(isRejected: false, vehicle: saved.first { $0.id == vehicle.id })
    }

    /// 删除车辆及其加油记录。
    func deleteVehicle(id: UUID) {
        let remaining = vehiclesAfterDeleting(id, from: vehicles)
        for entity in (try? context.fetch(FetchDescriptor<FuelEntryEntity>())) ?? [] where entity.vehicleId == id {
            context.delete(entity)
        }
        if let entity = vehicleEntity(id) {
            context.delete(entity)
        }
        for item in remaining {
            upsert(item)
        }
        persist()
        if selectedVehicleID == id {
            selectedVehicleID = remaining.first { $0.isDefault }?.id
        }
    }

    /// 保存加油记录。只取这一辆车的记录参与校验。
    @discardableResult
    func save(input: RecordInput) -> ValidationOutcome {
        let vehicle = vehicles.first { $0.id == input.vehicleId }
        let existing = records.filter { $0.vehicleId == input.vehicleId }
        let outcome = validateRecord(input, existing: existing, vehicle: vehicle, now: Date())
        guard let record = outcome.record else { return outcome }
        upsert(record)
        persist()
        return outcome
    }

    func deleteRecord(id: UUID) {
        if let entity = recordEntity(id) {
            context.delete(entity)
            persist()
        }
    }

    private func reload() {
        let vehicleEntities = (try? context.fetch(FetchDescriptor<VehicleEntity>())) ?? []
        let recordEntities = (try? context.fetch(FetchDescriptor<FuelEntryEntity>())) ?? []
        vehicles = vehicleEntities.map { $0.domain() }.sorted { $0.createdAt < $1.createdAt }
        records = recordEntities.map { $0.domain() }
        if selectedVehicle == nil {
            selectedVehicleID = vehicles.first { $0.isDefault }?.id ?? vehicles.first?.id
        }
    }

    private func persist() {
        try? context.save()
        reload()
    }

    private func upsert(_ vehicle: Vehicle) {
        if let entity = vehicleEntity(vehicle.id) {
            entity.replace(with: vehicle)
        } else {
            context.insert(VehicleEntity(vehicle: vehicle))
        }
    }

    private func upsert(_ record: FuelRecord) {
        if let entity = recordEntity(record.id) {
            entity.replace(with: record)
        } else {
            context.insert(FuelEntryEntity(record: record))
        }
    }

    private func vehicleEntity(_ id: UUID) -> VehicleEntity? {
        let target = id
        var descriptor = FetchDescriptor<VehicleEntity>(predicate: #Predicate { $0.id == target })
        descriptor.fetchLimit = 1
        return try? context.fetch(descriptor).first
    }

    private func recordEntity(_ id: UUID) -> FuelEntryEntity? {
        let target = id
        var descriptor = FetchDescriptor<FuelEntryEntity>(predicate: #Predicate { $0.id == target })
        descriptor.fetchLimit = 1
        return try? context.fetch(descriptor).first
    }

    private static let selectionKey = "xiaozhu.selectedVehicle"
}
