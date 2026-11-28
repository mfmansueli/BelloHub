//
//  ClientTagPicker.swift
//  BelloHub
//

import SwiftUI

/// "Tags" (D108): one row with the tags this client has ("VIP + Bridal", or "3 tags" once the names no longer fit one
/// glance) that pushes the list of her tags to tick (`ClientTagList`), "New tag" first. A new tag is saved in her
/// setup (it is not private to this client) and comes back ticked; a tag deleted from the list leaves the choice
/// (`onDeleted`).
struct ClientTagPicker: View {
    let tags: [Tag]
    let selected: [UUID]
    /// `newClient` or `clientEdit`: the first part of every identifier.
    let idPrefix: String
    let onToggle: (UUID) -> Void
    let onCreate: (String) -> Void
    var onDeleted: (UUID) -> Void = { _ in }

    @Environment(\.locale) private var locale

    var body: some View {
        ChoiceLink(
            title: LocalizedStringResource("clientForm.tags"),
            value: summary,
            placeholder: LocalizedStringResource("choice.none", defaultValue: "None"),
            identifier: "\(idPrefix).tagsRow"
        ) {
            ClientTagList(
                tags: tags, selection: selection, idPrefix: "\(idPrefix).tag", onCreate: onCreate, onDeleted: onDeleted
            )
        }
        .belloCard(cornerRadius: Radius.tile)
    }

    /// Her chosen tags in the order of her setup.
    private var summary: String? {
        let names = tags.filter { selected.contains($0.id) }.map(\.name)
        return ChoiceSummary.make(names).text(locale: locale) { count in
            LocalizedStringResource("clientForm.tags.count", defaultValue: "\(count) tags")
        }
    }

    /// The list ticks a set; the form keeps the tags in the order she added them, so each change goes through
    /// `onToggle`.
    private var selection: Binding<Set<UUID>> {
        Binding(
            get: { Set(selected) },
            set: { chosen in
                for id in Set(selected).symmetricDifference(chosen) { onToggle(id) }
            }
        )
    }
}
