//  ValidationOutcome.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：装载一次保存检查的拒绝原因、提示，以及通过后的规范化数据。

import Foundation

/// 保存前检查的结果。
/// isRejected 为真时不应写入。warnings 可以和成功保存同时存在。
/// 副作用：无。
/// 失败：拒绝时 record 或 vehicle 为 nil。
public struct ValidationOutcome: Equatable {
    public var isRejected: Bool
    public var rejections: [String]
    public var warnings: [String]
    public var vehicle: Vehicle?
    public var record: FuelRecord?

    public init(
        isRejected: Bool,
        rejections: [String] = [],
        warnings: [String] = [],
        vehicle: Vehicle? = nil,
        record: FuelRecord? = nil
    ) {
        self.isRejected = isRejected
        self.rejections = rejections
        self.warnings = warnings
        self.vehicle = vehicle
        self.record = record
    }
}

/// 记一笔表单的输入。未填的里程、油量和金额用 nil 表示。
/// 新建时是否加满默认为真，油量警告灯默认为假。
/// 副作用：无。
/// 失败：本类型不判断合法性。
public struct RecordInput: Equatable {
    public var id: UUID?
    public var vehicleId: UUID
    public var date: Date
    public var odometerKm: Decimal?
    public var fuelLiters: Decimal?
    public var unitPriceYuan: Decimal?
    public var totalCostYuan: Decimal?
    public var isFull: Bool
    public var fuelWarningLightOn: Bool
    public var fuelType: FuelType?
    public var station: String?
    public var note: String?

    public init(
        id: UUID? = nil,
        vehicleId: UUID,
        date: Date,
        odometerKm: Decimal? = nil,
        fuelLiters: Decimal? = nil,
        unitPriceYuan: Decimal? = nil,
        totalCostYuan: Decimal? = nil,
        isFull: Bool = true,
        fuelWarningLightOn: Bool = false,
        fuelType: FuelType? = nil,
        station: String? = nil,
        note: String? = nil
    ) {
        self.id = id
        self.vehicleId = vehicleId
        self.date = date
        self.odometerKm = odometerKm
        self.fuelLiters = fuelLiters
        self.unitPriceYuan = unitPriceYuan
        self.totalCostYuan = totalCostYuan
        self.isFull = isFull
        self.fuelWarningLightOn = fuelWarningLightOn
        self.fuelType = fuelType
        self.station = station
        self.note = note
    }
}
