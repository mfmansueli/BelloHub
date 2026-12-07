//
//  KeptDuplicates.swift
//  BelloHub
//

import Foundation

/// The copies she chose to keep apart when "Same service twice" or "Same tag twice" asked (D211), by
/// `DuplicateGroup.key`, so the offer comes once. On this iPhone only: on another one she is asked once more there.
struct KeptDuplicates {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var keys: Set<String> {
        Set(defaults.stringArray(forKey: DefaultsKey.keptDuplicates) ?? [])
    }

    func keep(_ keys: [String]) {
        defaults.set(Array(self.keys.union(keys)).sorted(), forKey: DefaultsKey.keptDuplicates)
    }
}
