//
//  KnowledgeChoiceList.swift
//  BelloHub
//

import SwiftUI

/// The list one knowledge row pushes (D108): her saved words for this list and the client's own, ticked when the
/// client has them, several at once until Done. "New allergy" (and so on) comes first and opens the same add sheet as
/// before (`OptionAddSheet`): what she types is added to the client and, unless she picks "Only this time", saved to
/// her list for every client; it comes back ticked. The sheet sits on this screen, so it shows over the list she is
/// looking at. A word she unticks keeps its row until she leaves, so a slip is undone with one more tap.
struct KnowledgeChoiceList: View {
    let section: KnowledgeSection
    /// The client's list as it is now.
    let entries: [String]
    /// Her saved words for this list, in her order.
    let saved: [String]
    /// False when there is no catalog to save to: the add sheet then hides its "save" choice.
    let canSave: Bool
    /// The ticked words, and every word the list shows.
    let onChoose: (Set<String>, [String]) -> Void
    /// The name to add, and whether to save it for reuse.
    let onAdd: (String, Bool) -> Void

    @State private var isAdding = false
    /// The rows as the list opened, so an unticked word of the client's own does not vanish under her finger.
    @State private var kept: [String] = []

    private var shown: [String] {
        KnowledgeChoice.options(saved: kept + saved, entries: entries)
    }

    var body: some View {
        ChoiceListView(
            title: section.titleResource,
            options: shown.map { ChoiceOption(id: $0, title: $0) },
            selection: .multiple(selection),
            idPrefix: "clientKnowledge.pick.\(section.rawValue)",
            addTitle: section.newTitle,
            onAdd: { isAdding = true }
        )
        .onAppear {
            if kept.isEmpty { kept = shown }
        }
        .sheet(isPresented: $isAdding) {
            OptionAddSheet(title: Text(section.title), existing: saved, canSave: canSave, onAdd: onAdd)
        }
    }

    private var selection: Binding<Set<String>> {
        let shown = shown
        return Binding(
            get: { KnowledgeChoice.chosen(among: shown, entries: entries) },
            set: { onChoose($0, shown) }
        )
    }
}
