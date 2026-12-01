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

    /// The client's list after one of her saved words was deleted from the pushed list (owner, 2026-11-28): the word
    /// leaves this client too, as a deleted item leaves every choice; nothing is saved until Done.
    static func removing(_ word: String, from entries: [String]) -> [String] {
        let wanted = key(word)
        return entries.filter { key($0) != wanted }
    }

    /// The client's list after she renamed one of her saved words from the pushed list: the entry that said the old
    /// word says the new one, in its place. When the client already has the new word, the old entry just goes.
    static func renaming(_ old: String, to new: String, in entries: [String]) -> [String] {
        let oldKey = key(old)
        let newKey = key(new)
        let hasNew = oldKey != newKey && entries.contains { key($0) == newKey }
        return entries.compactMap { entry in
            guard key(entry) == oldKey else { return entry }
            return hasNew ? nil : new
        }
    }

    /// The saved option a row of the list is, so Edit and Delete reach it; nil for a word only this client has.
    static func saved(_ word: String, in options: [SavedOption]) -> SavedOption? {
        let wanted = key(word)
        return options.first { key($0.name) == wanted }
    }

    private static func key(_ text: String) -> String {
        ClientMerger.comparisonKey(text.trimmingCharacters(in: .whitespacesAndNewlines))
    }
}
