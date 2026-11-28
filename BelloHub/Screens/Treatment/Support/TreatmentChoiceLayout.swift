//
//  TreatmentChoiceLayout.swift
//  BelloHub
//

import Foundation

/// How a list of her own options shows on the visit form (D108, owner rule 6): chips while they are few, every one a
/// single tap with gloves on, and one row that pushes the list once they are more than `chipLimit`, when a wall of
/// chips is slower to scan than a list with search. Used by her template's choice fields and the quick answers under a
/// written field. Pure.
enum TreatmentChoiceLayout: Equatable {
    case chips
    case list

    /// Up to this many options stay chips; one more and they become a pushed list.
    static let chipLimit = 6

    static func make(optionCount: Int) -> TreatmentChoiceLayout {
        optionCount > chipLimit ? .list : .chips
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
