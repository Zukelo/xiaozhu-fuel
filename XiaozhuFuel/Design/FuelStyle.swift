//  FuelStyle.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：提供各页面共用的颜色和数字展示，不读取数据库。

import SwiftUI
import XiaozhuFuelDomain

enum FuelStyle {
    static let ink = Color(red: 0.09, green: 0.29, blue: 0.24)
}

/// 把百公里油耗显示成固定两位。单位切换不在这个版本里。
func consumptionText(_ value: Decimal) -> String {
    formatScaled(value, fractionDigits: 2)
}

func yuanText(_ value: Decimal) -> String {
    formatScaled(value, fractionDigits: 2)
}

func distanceText(_ value: Decimal) -> String {
    let digits = fractionDigits(of: value) == 0 ? 0 : 1
    return formatScaled(value, fractionDigits: digits)
}
