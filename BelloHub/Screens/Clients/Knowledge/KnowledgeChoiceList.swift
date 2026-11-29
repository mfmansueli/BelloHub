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
///
/// Her saved words offer Edit (rename) and Delete, by swipe and long press, with Personalization's words and calls
/// (`SavedOptionEditing`, owner 2026-11-28); a word only this client has offers neither. A renamed word is renamed on
/// this client too; a deleted one leaves her list and this client's (`ClientKnowledgeViewModel.savedWordDeleted`).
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
    /// A saved word renamed (old, new) or deleted from here.
    var onRenamed: (String, String) -> Void = { _, _ in }
    var onDeleted: (String) -> Void = { _ in }

    @State private var isAdding = false
    /// The rows as the list opened, so an unticked word of the client's own does not vanish under her finger.
    @State private var kept: [String] = []
    @State private var editor: PersonalizationViewModel?
    @State private var renaming: SavedOption?
    @State private var deleting: SavedOption?
    @Environment(OptionCatalogService.self) private var options: OptionCatalogService?
    @Environment(ToastService.self) private var toasts: ToastService?

    private var shown: [String] {
        KnowledgeChoice.options(saved: kept + saved, entries: entries)
    }

    private var savedOptions: [SavedOption] {
        options?.options(in: section.optionContext) ?? []
    }

    var body: some View {
        let savedOptions = savedOptions
        ChoiceListView(
            title: section.titleResource,
            options: shown.map { word in
                ChoiceOption(
                    id: word, title: word, isEditable: KnowledgeChoice.saved(word, in: savedOptions) != nil
                )
            },
            selection: .multiple(selection),
            idPrefix: "clientKnowledge.pick.\(section.rawValue)",
            addTitle: section.newTitle,
            onAdd: { isAdding = true },
            onEdit: { word in renaming = KnowledgeChoice.saved(word, in: savedOptions) },
            onDelete: { word in deleting = KnowledgeChoice.saved(word, in: savedOptions) }
        )
        .onAppear {
            if kept.isEmpty { kept = shown }
            if editor == nil, let options { editor = PersonalizationViewModel(options: options, toasts: toasts) }
        }
        .belloSheet(isPresented: $isAdding) {
            OptionAddSheet(title: Text(section.title), existing: saved, canSave: canSave, onAdd: onAdd)
        }
        .savedOptionEditing(
            editor, renaming: $renaming, deleting: $deleting,
            onRenamed: { option, name in
                kept = KnowledgeChoice.renaming(option.name, to: name, in: kept)
                onRenamed(option.name, name)
            },
            onDeleted: { option in
                kept = KnowledgeChoice.removing(option.name, from: kept)
                onDeleted(option.name)
            }
        )
    }

    private var selection: Binding<Set<String>> {
        let shown = shown
        return Binding(
            get: { KnowledgeChoice.chosen(among: shown, entries: entries) },
            set: { onChoose($0, shown) }
        )
    }
}
