//  FuelInterval.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：表示由相邻两次加满推出的一段油耗。这个值不写入数据库。

import Foundation

/// 一次加满到下一次加满的计算结果。
/// 里程单位 km，油量单位 L，金额单位元，油耗单位 L/100km，每公里费用单位元/km。
/// totalCostYuan 为空表示这段里至少有一笔没填金额。
/// 副作用：无。
/// 失败：凑不出区间时调用方拿到空数组，而不是一个空区间对象。
public struct FuelInterval: Equatable, Sendable {
    public var vehicleId: UUID
    public var openingRecordId: UUID
    public var closingRecordId: UUID
    public var closingDate: Date
    public var includedRecordIds: [UUID]
    public var distanceKm: Decimal
    public var fuelLiters: Decimal
    public var totalCostYuan: Decimal?
    public var litersPer100km: Decimal
    public var costPerKm: Decimal?

    public init(
        vehicleId: UUID,
        openingRecordId: UUID,
        closingRecordId: UUID,
        closingDate: Date,
        includedRecordIds: [UUID],
        distanceKm: Decimal,
        fuelLiters: Decimal,
        totalCostYuan: Decimal?,
        litersPer100km: Decimal,
        costPerKm: Decimal?
    ) {
        self.vehicleId = vehicleId
        self.openingRecordId = openingRecordId
        self.closingRecordId = closingRecordId
        self.closingDate = closingDate
        self.includedRecordIds = includedRecordIds
        self.distanceKm = distanceKm
        self.fuelLiters = fuelLiters
        self.totalCostYuan = totalCostYuan
        self.litersPer100km = litersPer100km
        self.costPerKm = costPerKm
    }
}
