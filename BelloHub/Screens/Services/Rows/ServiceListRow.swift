//
//  ServiceListRow.swift
//  BelloHub
//

import SwiftUI

/// One service or package as a row of the Services list (L1): the lean `ServiceRow` as the button that opens it (on
/// its value when it waits for one, E3), on the row's surface, with D363's swipes: Edit and Delete trailing, Switch off
/// or on leading. The block draws the long-press menu (move, Reorder and the swipes' twins, `showsMenu` off); search
/// results use the same row with its own menu.
struct ServiceListRow: View {
    let service: Service
    let title: String
    let formatters: Formatters
    let onOpen: () -> Void
    let onDelete: () -> Void
    let onSetActive: (Bool) -> Void
    var showsMenu = true

    var body: some View {
        withActions
        // The swipe's two for VoiceOver, wherever the row is (list or search results).
        .itemStateAction(isOn: service.isActive, onSetOn: onSetActive)
        .accessibilityAction(named: Text("services.delete.action"), onDelete)
        .accessibilityIdentifier("services.row.\(service.id.uuidString)")
        .confirmationRow(service.id)
        .accessibilityHint(Text("services.row.hint"))
    }

    /// A second menu on the row would hide the block's, so the row adds its own only where nothing else does.
    @ViewBuilder
    private var withActions: some View {
        if showsMenu {
            button.swipeRowActions(actions)
        } else {
            button.swipeRowSwipes(actions)
        }
    }

    private var button: some View {
        Button(action: onOpen) {
            ServiceRow(service: service, title: title, formatters: formatters)
        }
        .buttonStyle(.belloRow)
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md))
    }

    private var actions: SwipeRowActions {
        Self.actions(for: service, onOpen: onOpen, onDelete: onDelete, onSetActive: onSetActive)
    }

    /// Edit (it opens the service), Delete and Switch off / Switch on of one service (D363): its swipes, and the same
    /// in its long-press menu.
    static func actions(
        for service: Service, onOpen: @escaping () -> Void, onDelete: @escaping () -> Void,
        onSetActive: @escaping (Bool) -> Void
    ) -> SwipeRowActions {
        SwipeRowActions(
            edit: .init(identifier: "services.editAction.\(service.id.uuidString)", perform: onOpen),
            delete: .init(
                title: Text("services.delete.action"), identifier: "services.deleteAction.\(service.id.uuidString)",
                perform: onDelete
            ),
            state: .init(
                isOn: service.isActive, identifier: "services.activeAction.\(service.id.uuidString)",
                onSetOn: onSetActive
            )
        )
    }
}
