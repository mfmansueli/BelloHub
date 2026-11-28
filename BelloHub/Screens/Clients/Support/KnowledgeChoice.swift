//
//  KnowledgeChoice.swift
//  BelloHub
//

import Foundation

/// The pushed list of one knowledge list (D108): her saved words for it, then the words this client has that she
/// never saved, each once, ticked when the client's list says it. Ticking adds the word at the end, unticking removes
/// it; "the same" ignores case, accents and the spaces around it, as `KnowledgeListRules` does. Pure.
enum KnowledgeChoice {
    /// Her saved words in her order, then the client's own words not among them, without repeats or empty ones.
    static func options(saved: [String], entries: [String]) -> [String] {
        var seen = Set<String>()
        return (saved + entries).compactMap { name in
            let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty, seen.insert(key(trimmed)).inserted else { return nil }
            return trimmed
        }
    }

    /// The options the client's list already says.
    static func chosen(among options: [String], entries: [String]) -> Set<String> {
        let keys = Set(entries.map(key))
        return Set(options.filter { keys.contains(key($0)) })
    }

    /// The client's list after the ticks changed from `entries` to `chosen`: an option no longer ticked is removed,
    /// a newly ticked one is added at the end in the order of `options`; every other entry stays where it is.
    static func applying(_ chosen: Set<String>, among options: [String], to entries: [String]) -> [String] {
        let chosenKeys = Set(chosen.map(key))
        let offeredKeys = Set(options.map(key))
        var result = entries.filter { entry in
            let entryKey = key(entry)
            return !offeredKeys.contains(entryKey) || chosenKeys.contains(entryKey)
        }
        for option in options where chosenKeys.contains(key(option)) {
            if case .added(let updated) = KnowledgeListRules.adding(option, to: result) { result = updated }
        }
        return result
    }

    private static func key(_ text: String) -> String {
        ClientMerger.comparisonKey(text.trimmingCharacters(in: .whitespacesAndNewlines))
    }
}
