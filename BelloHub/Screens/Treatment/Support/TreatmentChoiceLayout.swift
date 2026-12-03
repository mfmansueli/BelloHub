//
//  TreatmentChoiceLayout.swift
//  BelloHub
//

import Foundation

/// How a list of her own options shows on the visit form (D163, R3): a list with a check where she is, and "All
/// options" when there are more than `inPlaceLimit`, which pushes the native list with search, swipe and every option.
/// Used by her template's choice fields, the products and the quick answers under a written field. Pure.
enum TreatmentChoiceLayout {
    /// Up to this many options open in place; a chosen one always shows.
    static let inPlaceLimit = 8

    /// The options that show in place: the first ones, and every chosen one after them.
    static func inPlace(_ options: [String], isChosen: (String) -> Bool) -> [String] {
        guard options.count > inPlaceLimit else { return options }
        return options.enumerated().filter { $0.offset < inPlaceLimit || isChosen($0.element) }.map(\.element)
    }

    /// The options a pushed list shows: `base` in its order, then what is already chosen but not among them (a
    /// product typed once, a choice used only on this record), so every chosen one shows with its check mark. The same
    /// name with other spaces or letter case is the same option (`OptionNameRules`).
    static func options(_ base: [String], including chosen: [String]) -> [String] {
        let unique = OptionNameRules.unique(base)
        return unique + OptionNameRules.unique(chosen.filter { OptionNameRules.match($0, in: unique) == nil })
    }

    /// The options of `options` that `current` holds, spelled as the list spells them, so a product typed
    /// "serum a" checks "Serum A".
    static func checked(_ options: [String], current: [String]) -> Set<String> {
        Set(options.filter { OptionNameRules.match($0, in: current) != nil })
    }

    /// The answer after the list's check marks changed to `chosen`: what was already picked keeps its place and its
    /// spelling, and a newly checked option goes after it, in the list's order.
    static func choosing(_ chosen: Set<String>, current: [String], order: [String]) -> [String] {
        let marks = Array(chosen)
        let kept = current.filter { OptionNameRules.match($0, in: marks) != nil }
        let added = order.filter { chosen.contains($0) && OptionNameRules.match($0, in: kept) == nil }
        return kept + added
    }
}
