//
//  ClientRowActions.swift
//  BelloHub
//

import SwiftUI

/// The jobs she opens a record for most, as a client row's swipe actions and long-press menu (CLI-24): a new
/// appointment, a message and, when the number can be dialed, a call. The same buttons serve both, so the two never
/// drift apart. The tints are `SwipePalette`'s: the system draws the swipe titles in white, which the brand orange and
/// the dark-mode text tokens left under 4.5:1.
struct ClientRowActions: View {
    let clientID: UUID
    let canCall: Bool
    let onBook: () -> Void
    let onMessage: () -> Void
    let onCall: () -> Void

    var body: some View {
        Button(action: onBook) {
            Label { Text("clients.row.book") } icon: { Image(icon: .calendar) }
        }
        .tint(SwipePalette.primary)
        .accessibilityIdentifier("clients.row.book.\(clientID.uuidString)")
        Button(action: onMessage) {
            Label { Text("clientProfile.message") } icon: { Image(icon: .chat) }
        }
        .tint(SwipePalette.positive)
        .accessibilityIdentifier("clients.row.message.\(clientID.uuidString)")
        if canCall {
            Button(action: onCall) {
                Label { Text("clientProfile.call") } icon: { Image(icon: .phone) }
            }
            .tint(SwipePalette.calm)
            .accessibilityIdentifier("clients.row.call.\(clientID.uuidString)")
        }
    }
}

#Preview {
    List {
        Text(verbatim: "Ana Costa")
            .swipeActions {
                ClientRowActions(clientID: UUID(), canCall: true, onBook: {}, onMessage: {}, onCall: {})
            }
            .contextMenu {
                ClientRowActions(clientID: UUID(), canCall: true, onBook: {}, onMessage: {}, onCall: {})
            }
    }
}
