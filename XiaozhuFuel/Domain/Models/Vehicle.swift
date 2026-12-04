//  Vehicle.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：描述一辆本地车辆。这里不保存加油记录。

import Foundation

/// 一辆车的资料。
/// 油箱容量单位是 L。时间为绝对时间。
/// 副作用：无。
/// 失败：字段是否可保存由校验函数决定，本类型不拒绝数据。
public struct Vehicle: Identifiable, Equatable, Sendable {
    public var id: UUID
    public var name: String
    public var plateNumber: String?
    public var fuelType: FuelType?
    public var tankCapacityLiters: Decimal?
    public var isDefault: Bool
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        name: String,
        plateNumber: String? = nil,
        fuelType: FuelType? = nil,
        tankCapacityLiters: Decimal? = nil,
        isDefault: Bool = false,
        createdAt: Date,
        updatedAt: Date
    ) {
        self.id = id
        self.name = name
        self.plateNumber = plateNumber
        self.fuelType = fuelType
        self.tankCapacityLiters = tankCapacityLiters
        self.isDefault = isDefault
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
