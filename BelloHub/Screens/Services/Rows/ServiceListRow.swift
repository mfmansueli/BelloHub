//
//  ServiceListRow.swift
//  BelloHub
//

import SwiftUI

/// One service or package as a row of the Services list (L1): the lean `ServiceRow` as the button that opens it (on
/// its value when it waits for one, E3), on the row's surface, with the trailing swipe (delete, switch off or on). The
/// block adds the long-press menu (move, Reorder and the swipe's twins). Search results use the same row.
struct ServiceListRow: View {
    let service: Service
    let title: String
    let formatters: Formatters
    let onOpen: () -> Void
    let onDelete: () -> Void
    let onSetActive: (Bool) -> Void

    var body: some View {
        Button(action: onOpen) {
            ServiceRow(service: service, title: title, formatters: formatters)
        }
        .buttonStyle(.belloRow)
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md))
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            ServiceRowActions(service: service, place: .swipe, onDelete: onDelete, onSetActive: onSetActive)
        }
        .accessibilityIdentifier("services.row.\(service.id.uuidString)")
        .confirmationRow(service.id)
        .accessibilityHint(Text("services.row.hint"))
    }
}
