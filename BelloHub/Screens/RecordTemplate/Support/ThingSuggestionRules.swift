//
//  ThingSuggestionRules.swift
//  BelloHub
//

import Foundation

/// One list of suggestions per thing (More canvas item 19, D292). The things the app brings with words of their own
/// (the client's allergies, sensitivities, preferences and requests; the reaction and the aftercare) keep their words
/// in her sealed `SavedOption` list; the reaction and the aftercare also start with her profession's words, until she
/// changes the list (`RecordTemplate.ownedLists`), as a catalog field's quick answers do (`replacesCatalogAnswers`).
/// Pure, so the merge and the write plan are tested without a vault.
enum ThingSuggestionRules {
    /// What the list offers now, in her order: her saved words, then the profession's words she has not saved,
    /// archived or changed (none once the list is hers).
    static func active(saved: [SavedOption], professionWords: [String], isOwned: Bool) -> [String] {
        let mine = saved.filter { !$0.isArchived }.sorted { $0.position < $1.position }.map(\.name)
        guard !isOwned else { return mine }
        let known = saved.map(\.name)
        return mine + OptionNameRules.unique(professionWords).filter { OptionNameRules.match($0, in: known) == nil }
    }

    /// The archived words, in the order they were archived.
    static func archived(saved: [SavedOption]) -> [String] {
        saved.filter(\.isArchived).sorted { $0.position < $1.position }.map(\.name)
    }

    /// What to write so the stored list becomes exactly `active` then `archived`: an option keeps its id when its
    /// name is still there (spaces and letter case aside), a new word gets a new option, and an option whose word is
    /// gone is deleted. Positions follow the new order. Records keep the words they were written with.
    static func plan(
        _ context: OptionContext, saved: [SavedOption], active: [String], archived: [String], now: Date,
        makeID: () -> UUID
    ) -> (save: [SavedOption], delete: [UUID]) {
        var pool = saved.filter { $0.context == context }
        var result: [SavedOption] = []
        for (position, (name, isArchived)) in (active.map { ($0, false) } + archived.map { ($0, true) }).enumerated() {
            var option: SavedOption
            if let index = pool.firstIndex(where: { OptionNameRules.key($0.name) == OptionNameRules.key(name) }) {
                option = pool.remove(at: index)
            } else {
                option = SavedOption(id: makeID(), context: context, name: name, createdAt: now)
            }
            option.name = name
            option.position = position
            option.isArchived = isArchived
            result.append(option)
        }
        let before = Dictionary(saved.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return (result.filter { before[$0.id] != $0 }, pool.map(\.id))
    }
}
