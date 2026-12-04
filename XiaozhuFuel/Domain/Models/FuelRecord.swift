//  FuelRecord.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：描述同一辆车上的一条加油记录。

import Foundation

/// 一条加油记录。
/// 里程单位 km，油量单位 L，单价单位元/L，总价单位元。
/// 油量警告灯只记录加油前灯是否亮着，不参与油耗计算。
/// 副作用：无。
/// 失败：缺字段或里程冲突时由校验函数拒绝，本类型不拦截。
public struct FuelRecord: Identifiable, Equatable, Sendable {
    public var id: UUID
    public var vehicleId: UUID
    public var date: Date
    public var odometerKm: Decimal
    public var fuelLiters: Decimal
    public var unitPriceYuan: Decimal?
    public var totalCostYuan: Decimal?
    public var isFull: Bool
    public var fuelWarningLightOn: Bool
    public var fuelType: FuelType?
    public var station: String?
    public var note: String?
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        vehicleId: UUID,
        date: Date,
        odometerKm: Decimal,
        fuelLiters: Decimal,
        unitPriceYuan: Decimal? = nil,
        totalCostYuan: Decimal? = nil,
        isFull: Bool,
        fuelWarningLightOn: Bool = false,
        fuelType: FuelType? = nil,
        station: String? = nil,
        note: String? = nil,
        createdAt: Date = Date(timeIntervalSince1970: 0),
        updatedAt: Date = Date(timeIntervalSince1970: 0)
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
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
