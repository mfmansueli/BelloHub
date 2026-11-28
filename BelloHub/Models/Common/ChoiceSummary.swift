//
//  ChoiceSummary.swift
//  BelloHub
//

import Foundation

/// What the form row of a multiple choice shows (D108): nothing chosen, the names when they are few ("Brow
/// lamination + Tint"), or only how many once the names would no longer fit one glance ("3 tags"). The caller words
/// the count with its own plural string. Pure.
enum ChoiceSummary: Equatable, Sendable {
    case none
    case names(String)
    case count(Int)

    /// Up to this many names are shown; more become a count.
    static let namedLimit = 2
    /// Between the names. A plus reads the same in every script and does not suggest the end of a sentence.
    static let separator = " + "

    static func make(_ names: [String]) -> ChoiceSummary {
        let kept = names.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        if kept.isEmpty { return .none }
        if kept.count <= namedLimit { return .names(kept.joined(separator: separator)) }
        return .count(kept.count)
    }
}
