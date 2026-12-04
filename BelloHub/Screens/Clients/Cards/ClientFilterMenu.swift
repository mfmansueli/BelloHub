//
//  ClientFilterMenu.swift
//  BelloHub
//

import SwiftUI

/// The client list's filter (`FilterMenu`, D167): everyone, who has something new, the questions she asks most, and one
/// choice per tag.
struct ClientFilterMenu: View {
    let filters: [ClientListFilter]
    @Binding var selection: ClientListFilter
    let tagsByID: [UUID: Tag]
    /// Clients with something new, for "To see 2".
    var reviewCount = 0
    @Environment(\.locale) private var locale

    var body: some View {
        FilterMenu(
            selection: $selection, all: .all, options: filters.filter { $0 != .all }, label: label,
            identifier: "clients.filters", optionIdentifier: { "clients.filter.\($0.identifier)" }
        )
    }

    private func label(for filter: ClientListFilter) -> Text {
        switch filter {
        case .all: Text("clients.filter.all")
        case .toReview:
            Text(LocalizedStringResource("clients.filter.toReview", defaultValue: "To see \(reviewCount)")
                .localized(in: locale))
        case .dueToReturn: Text("clients.filter.dueToReturn")
        case .cancelsOften: Text("clients.filter.cancelsOften")
        case .new: Text("clients.filter.new")
        case .archived: Text("clients.filter.archived")
        case .tag(let id): Text(verbatim: tagsByID[id]?.name ?? "")
        }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var selection = ClientListFilter.all
    ClientFilterMenu(
        filters: [.all, .dueToReturn, .cancelsOften, .new, .archived], selection: $selection, tagsByID: [:]
    )
}
#endif
