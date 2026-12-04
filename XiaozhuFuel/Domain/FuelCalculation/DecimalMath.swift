//  DecimalMath.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：用十进制定点小数做金额舍入，避免二进制浮点误差。

import Foundation

/// 按四舍五入保留指定位数。正数在中间值时远离 0。
/// - Parameter value: 待舍入的数。
/// - Parameter scale: 保留的小数位数。
/// - Returns: 舍入后的小数。
/// - 副作用：无。
/// - 失败：无。
public func roundedDecimal(_ value: Decimal, scale: Int) -> Decimal {
    var source = value
    var result = Decimal()
    NSDecimalRound(&result, &source, scale, .plain)
    return result
}

/// 小数部分的位数。400 的结果是 0，8.12 的结果是 2。
/// 副作用：无。失败：无。
public func fractionDigits(of value: Decimal) -> Int {
    max(0, -value.exponent)
}
