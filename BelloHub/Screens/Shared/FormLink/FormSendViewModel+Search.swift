//
//  FormSendViewModel+Search.swift
//  BelloHub
//

import Foundation

/// The search over the forms she can send, only once the list is long (D151).
extension FormSendViewModel {
    /// The choices to show: the one chosen when she came from a form's page, else all, or those she searches for. The
    /// chosen one stays in sight: "Create link" is about it.
    var visibleChoices: [FormSendChoice] {
        if showsOnlySelected, let selected { return [selected] }
        guard isSearching else { return choices }
        return choices.filter { $0.id == selectedID || matches($0) }
    }

    var showsSearch: Bool {
        phase == .choosing && !(showsOnlySelected && selected != nil)
            && ChoiceSearch.showsSearch(optionCount: choices.count)
    }

    var hasNoMatch: Bool { isSearching && !choices.contains(where: matches) }

    private var isSearching: Bool {
        showsSearch && !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func matches(_ choice: FormSendChoice) -> Bool {
        let health = String(interface: LocalizedStringResource("formSend.choice.health"))
        return ChoiceSearch.matches(
            [choice.title ?? health], query: query.trimmingCharacters(in: .whitespacesAndNewlines)
        )
    }
}
