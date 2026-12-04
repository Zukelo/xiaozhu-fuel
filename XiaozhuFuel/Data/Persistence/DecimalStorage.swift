//  DecimalStorage.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：把定点小数存成不随地区变化的字符串，避免 SwiftData 用二进制浮点保存金额。

import Foundation

/// 金额、油量和里程进出数据库时使用的文本格式。
/// 副作用：无。
/// 失败：无法解析的文本返回 nil，调用方按缺字段处理。
enum DecimalStorage {
    static func encode(_ value: Decimal?) -> String? {
        guard let value else { return nil }
        return NSDecimalNumber(decimal: value).stringValue
    }

    static func decode(_ text: String?) -> Decimal? {
        guard let text, !text.isEmpty else { return nil }
        return Decimal(string: text, locale: Locale(identifier: "en_US_POSIX"))
    }
}
