//
//  FormsLibrarySections.swift
//  BelloHub
//

import Foundation

/// The sections of Forms and consents (F1, D218): the health form, her forms, her consents, what she left half-done,
/// and the archive last. A search (F1s) keeps only the forms, consents and drafts whose name matches, in their
/// sections, and hides the rows that are always there (the health form, the archive). The one owner of what F1 lists.
struct FormsLibrarySections {
    let forms: [CustomForm]
    let consents: [CustomForm]
    let drafts: [CustomFormDraft]
    /// She typed something: only what matches shows.
    let isSearching: Bool

    /// A search found nothing: said once, in place of the sections.
    var hasNoMatch: Bool { isSearching && forms.isEmpty && consents.isEmpty && drafts.isEmpty }

    /// The health form and the archive row show only while she is not searching.
    var showsFixedRows: Bool { !isSearching }

    /// `active` are her forms that are not archived, in the library's order.
    static func make(active: [CustomForm], drafts: [CustomFormDraft], query: String) -> FormsLibrarySections {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let isSearching = !trimmed.isEmpty
        let shown = active.filter { ChoiceSearch.matches([$0.title], query: trimmed) }
        return FormsLibrarySections(
            forms: shown.filter { $0.kind == .questions },
            consents: shown.filter { $0.kind == .consent },
            drafts: drafts.filter { ChoiceSearch.matches([$0.form.title], query: trimmed) },
            isSearching: isSearching
        )
    }

    /// The search is a button in the bar (F1, F1s) as soon as she has something of her own to look for; the empty
    /// state has nothing to search.
    static func showsSearch(formCount: Int, draftCount: Int) -> Bool {
        formCount + draftCount > 0
    }
}
