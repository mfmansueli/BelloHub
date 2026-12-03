//
//  NumberSteps.swift
//  BelloHub
//

import Foundation

/// One more or one less of a number she types (D163, R6): the stored answer stays what she could have typed. Pure.
enum NumberSteps {
    /// The text after a step of one; never under zero. Text that is not a number starts at one.
    static func stepped(_ text: String, by step: Int, locale: Locale) -> String {
        let separator = locale.decimalSeparator ?? "."
        let plain = text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: separator, with: ".")
        let current = Decimal(string: plain, locale: Locale(identifier: "en_US_POSIX")) ?? 0
        let next = max(current + Decimal(step), 0)
        return "\(next)".replacingOccurrences(of: ".", with: separator)
    }
}
