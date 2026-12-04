//  FuelEntities.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：SwiftData 中的车辆和加油记录。只保存原始字段，不保存油耗区间。

import Foundation
import SwiftData
import XiaozhuFuelDomain

/// 本地车辆表。
/// 副作用：由 SwiftData 写入本地库。
/// 失败：模型迁移不在本版本处理，字段从第一版就固定。
@Model
final class VehicleEntity {
    var id: UUID
    var name: String
    var plateNumber: String?
    var fuelTypeRaw: String?
    var tankCapacity: String?
    var isDefault: Bool
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID,
        name: String,
        plateNumber: String?,
        fuelTypeRaw: String?,
        tankCapacity: String?,
        isDefault: Bool,
        createdAt: Date,
        updatedAt: Date
    ) {
        self.id = id
        self.name = name
        self.plateNumber = plateNumber
        self.fuelTypeRaw = fuelTypeRaw
        self.tankCapacity = tankCapacity
        self.isDefault = isDefault
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    convenience init(vehicle: Vehicle) {
        self.init(
            id: vehicle.id,
            name: vehicle.name,
            plateNumber: vehicle.plateNumber,
            fuelTypeRaw: vehicle.fuelType?.rawValue,
            tankCapacity: DecimalStorage.encode(vehicle.tankCapacityLiters),
            isDefault: vehicle.isDefault,
            createdAt: vehicle.createdAt,
            updatedAt: vehicle.updatedAt
        )
    }

    /// 转成领域模型。油品原始值无法识别时，油品为空。
    func domain() -> Vehicle {
        Vehicle(
            id: id,
            name: name,
            plateNumber: plateNumber,
            fuelType: fuelTypeRaw.flatMap(FuelType.init(rawValue:)),
            tankCapacityLiters: DecimalStorage.decode(tankCapacity),
            isDefault: isDefault,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }

    func replace(with vehicle: Vehicle) {
        name = vehicle.name
        plateNumber = vehicle.plateNumber
        fuelTypeRaw = vehicle.fuelType?.rawValue
        tankCapacity = DecimalStorage.encode(vehicle.tankCapacityLiters)
        isDefault = vehicle.isDefault
        updatedAt = vehicle.updatedAt
    }
}

/// 本地加油记录表。油量警告灯是独立字段，计算油耗时不读取它。
@Model
final class FuelEntryEntity {
    var id: UUID
    var vehicleId: UUID
    var date: Date
    var odometer: String
    var fuelVolume: String
    var unitPrice: String?
    var totalCost: String?
    var isFull: Bool
    var fuelWarningLightOn: Bool
    var fuelTypeRaw: String?
    var station: String?
    var note: String?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID,
        vehicleId: UUID,
        date: Date,
        odometer: String,
        fuelVolume: String,
        unitPrice: String?,
        totalCost: String?,
        isFull: Bool,
        fuelWarningLightOn: Bool,
        fuelTypeRaw: String?,
        station: String?,
        note: String?,
        createdAt: Date,
        updatedAt: Date
    ) {
        self.id = id
        self.vehicleId = vehicleId
        self.date = date
        self.odometer = odometer
        self.fuelVolume = fuelVolume
        self.unitPrice = unitPrice
        self.totalCost = totalCost
        self.isFull = isFull
        self.fuelWarningLightOn = fuelWarningLightOn
        self.fuelTypeRaw = fuelTypeRaw
        self.station = station
        self.note = note
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    convenience init(record: FuelRecord) {
        self.init(
            id: record.id,
            vehicleId: record.vehicleId,
            date: record.date,
            odometer: DecimalStorage.encode(record.odometerKm) ?? "0",
            fuelVolume: DecimalStorage.encode(record.fuelLiters) ?? "0",
            unitPrice: DecimalStorage.encode(record.unitPriceYuan),
            totalCost: DecimalStorage.encode(record.totalCostYuan),
            isFull: record.isFull,
            fuelWarningLightOn: record.fuelWarningLightOn,
            fuelTypeRaw: record.fuelType?.rawValue,
            station: record.station,
            note: record.note,
            createdAt: record.createdAt,
            updatedAt: record.updatedAt
        )
    }

    /// 转成领域模型。里程或油量无法解析时按 0，随后会被校验拒绝。
    func domain() -> FuelRecord {
        FuelRecord(
            id: id,
            vehicleId: vehicleId,
            date: date,
            odometerKm: DecimalStorage.decode(odometer) ?? 0,
            fuelLiters: DecimalStorage.decode(fuelVolume) ?? 0,
            unitPriceYuan: DecimalStorage.decode(unitPrice),
            totalCostYuan: DecimalStorage.decode(totalCost),
            isFull: isFull,
            fuelWarningLightOn: fuelWarningLightOn,
            fuelType: fuelTypeRaw.flatMap(FuelType.init(rawValue:)),
            station: station,
            note: note,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }

    func replace(with record: FuelRecord) {
        vehicleId = record.vehicleId
        date = record.date
        odometer = DecimalStorage.encode(record.odometerKm) ?? odometer
        fuelVolume = DecimalStorage.encode(record.fuelLiters) ?? fuelVolume
        unitPrice = DecimalStorage.encode(record.unitPriceYuan)
        totalCost = DecimalStorage.encode(record.totalCostYuan)
        isFull = record.isFull
        fuelWarningLightOn = record.fuelWarningLightOn
        fuelTypeRaw = record.fuelType?.rawValue
        station = record.station
        note = record.note
        updatedAt = record.updatedAt
    }
}
