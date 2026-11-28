//
//  ClientTagList.swift
//  BelloHub
//

import SwiftUI

/// The list "Tags" pushes from the client form (D108): her tags to tick, several at once until Done, and "New tag"
/// first, which asks for the name in the system alert; the tag it makes comes back ticked
/// (`ClientFormViewModel.addTag(named:)`). The alert sits on this screen, not on the form under it, so it shows over
/// the list she is looking at.
struct ClientTagList: View {
    let tags: [Tag]
    let selection: Binding<Set<UUID>>
    /// `newClient.tag` or `clientEdit.tag`: rows `<idPrefix>.<index>`, `<idPrefix>.newButton`.
    let idPrefix: String
    let onCreate: (String) -> Void

    @State private var showsNewTag = false
    @State private var newTagName = ""

    var body: some View {
        ChoiceListView(
            title: LocalizedStringResource("clientForm.tags"),
            options: tags.map { ChoiceOption(id: $0.id, title: $0.name) },
            selection: .multiple(selection),
            idPrefix: idPrefix,
            addTitle: "tags.new",
            onAdd: { showsNewTag = true },
            emptyIcon: .tag,
            emptyTitle: "tags.empty.title",
            emptyMessage: "tags.empty.message"
        )
        .alert(Text("onb.tags.newTitle"), isPresented: $showsNewTag) {
            TextField(text: $newTagName) { Text("onb.tags.namePrompt") }
                .accessibilityIdentifier("\(idPrefix).nameField")
            Button { commit() } label: { Text("onb.tags.add") }
                .accessibilityIdentifier("\(idPrefix).addButton")
            Button(role: .cancel) { newTagName = "" } label: { Text("common.cancel") }
        }
    }

    private func commit() {
        onCreate(newTagName)
        newTagName = ""
    }
}
