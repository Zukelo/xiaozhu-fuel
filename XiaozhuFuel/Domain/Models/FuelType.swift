//  FuelType.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：表示车辆和单次加油可以选择的油品。

import Foundation

/// 加油记录和车辆资料使用的油品。
/// 输入和输出都是枚举值，不带单位。
/// 副作用：无。
/// 失败：界面传入未知原始值时，持久化层得到 nil，不猜测油品。
public enum FuelType: String, Codable, CaseIterable, Sendable, Equatable {
    case gasoline92
    case gasoline95
    case gasoline98
    case diesel0
    case other

    /// 给界面使用的中文名称。
    public var title: String {
        switch self {
        case .gasoline92: return "92#"
        case .gasoline95: return "95#"
        case .gasoline98: return "98#"
        case .diesel0: return "0#柴油"
        case .other: return "其他"
        }
    }
}
