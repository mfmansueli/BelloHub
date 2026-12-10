//
//  ServiceRowActions.swift
//  BelloHub
//

import SwiftUI

/// Delete and Switch off / Switch on of one service: its swipe, and the same two in its long-press menu.
struct ServiceRowActions: View {
    let service: Service
    let place: SwipeDeleteButton.Place
    let onDelete: () -> Void
    let onSetActive: (Bool) -> Void

    var body: some View {
        SwipeDeleteButton(
            title: Text("services.delete.action"), place: place,
            identifier: "services.deleteAction.\(service.id.uuidString)", action: onDelete
        )
        Button { onSetActive(!service.isActive) } label: {
            Text(service.isActive ? "services.switchOff" : "services.switchOn")
        }
        .tint(SwipePalette.positive)
        .accessibilityIdentifier("services.activeAction.\(service.id.uuidString)")
    }
}
