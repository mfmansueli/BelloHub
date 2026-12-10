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
            Actions(service: service, place: .swipe, onDelete: onDelete, onSetActive: onSetActive)
        }
        // The swipe's two for VoiceOver, wherever the row is (list or search results).
        .accessibilityAction(named: Text(service.isActive ? "services.switchOff" : "services.switchOn")) {
            onSetActive(!service.isActive)
        }
        .accessibilityAction(named: Text("services.delete.action"), onDelete)
        .accessibilityIdentifier("services.row.\(service.id.uuidString)")
        .confirmationRow(service.id)
        .accessibilityHint(Text("services.row.hint"))
    }

    /// Delete and Switch off / Switch on of one service: its swipe, and the same two in its long-press menu.
    struct Actions: View {
        let service: Service
        let place: SwipeDeleteButton.Place
        let onDelete: () -> Void
        let onSetActive: (Bool) -> Void

        // Delete leads a swipe (the full swipe) and ends a menu, where the destructive item goes last.
        var body: some View {
            if place == .swipe { delete }
            Button { onSetActive(!service.isActive) } label: {
                Text(service.isActive ? "services.switchOff" : "services.switchOn")
            }
            .tint(SwipePalette.positive)
            .accessibilityIdentifier("services.activeAction.\(service.id.uuidString)")
            if place == .menu { delete }
        }

        private var delete: some View {
            SwipeDeleteButton(
                title: Text("services.delete.action"), place: place,
                identifier: "services.deleteAction.\(service.id.uuidString)", action: onDelete
            )
        }
    }
}
