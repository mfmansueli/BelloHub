//
//  ClientMist.swift
//  BelloHub
//

import SwiftUI

/// A whole page on a client's own mist (D164): her two colors drift behind it, and the words on it know.
private struct ClientMist: ViewModifier {
    let clientID: UUID?

    func body(content: Content) -> some View {
        content
            .background { MistBackdrop(pair: clientID.map { .pair(for: $0.uuidString) }) }
            .environment(\.isOnMist, true)
    }
}

extension View {
    func onClientMist(_ clientID: UUID?) -> some View {
        modifier(ClientMist(clientID: clientID))
    }
}
