//
//  OptionChipsRules.swift
//  BelloHub
//

import Foundation

/// What a tap on an option chip does (D126), one owner for every chip picker: in a single choice the tapped word is
/// chosen, and tapping the chosen one clears it; in a multiple choice the word is turned on or off, and the chosen
/// words keep the picker's order, with any word the picker no longer offers kept at the end (a word from an older
/// record is never dropped by a tap on another one).
enum OptionChipsRules {
    static func tappedSingle(_ option: String, current: String?) -> String? {
        current == option ? nil : option
    }

    static func tappedMultiple(_ option: String, in chosen: [String], order: [String]) -> [String] {
        var set = chosen
        if let index = set.firstIndex(of: option) {
            set.remove(at: index)
        } else {
            set.append(option)
        }
        let offered = order.filter { set.contains($0) }
        let others = set.filter { !order.contains($0) }
        return offered + others
    }
}
