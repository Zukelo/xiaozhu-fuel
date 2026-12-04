//  DisplayFormat.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：把内部油耗和金额收成稳定的两位展示文本。

import Foundation

/// 把 L/100km 换成 km/L。只用于展示，不写回油量或里程。
/// - Parameter litersPer100km: 百公里油耗，单位 L/100km，必须大于 0。
/// - Returns: 每升可行驶公里数。
/// - 副作用：无。
/// - 失败：传入 0 时返回 0，调用方不应展示。
public func kilometersPerLiter(from litersPer100km: Decimal) -> Decimal {
    guard litersPer100km != 0 else { return 0 }
    return 100 / litersPer100km
}

/// 按四舍五入生成不带千分位的小数字符串。
/// - Parameter value: 内部精确值。
/// - Parameter fractionDigits: 展示位数。
/// - Returns: 例如 7 显示为 "7.00"。
/// - 副作用：无。
/// - 失败：格式器无法输出时退回定点数字的默认文本。
public func formatScaled(_ value: Decimal, fractionDigits: Int) -> String {
    let rounded = roundedDecimal(value, scale: fractionDigits)
    let formatter = NumberFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.numberStyle = .decimal
    formatter.usesGroupingSeparator = false
    formatter.minimumFractionDigits = fractionDigits
    formatter.maximumFractionDigits = fractionDigits
    formatter.roundingMode = .halfUp
    return formatter.string(from: NSDecimalNumber(decimal: rounded)) ?? NSDecimalNumber(decimal: rounded).stringValue
}
