//
//  ClientMist.swift
//  BelloHub
//

import SwiftUI

/// A whole page, or a sheet opened from her record or her appointment, on a client's own mist (D164, D270): her two
/// colors drift behind it, and the words on it know. The sheet says whose it is (client-and-visit canvas decision 1).
private struct ClientMist: ViewModifier {
    let clientID: UUID?

    func body(content: Content) -> some View {
        content
            .background { MistBackdrop(pair: clientID.map { .pair(for: $0.uuidString) }) }
            .environment(\.isOnMist, true)
    }
}

extension View {
    /// The client's own mist behind a page or a sheet; the brand's when `clientID` is nil.
    func onClientMist(_ clientID: UUID?) -> some View {
        modifier(ClientMist(clientID: clientID))
    }
}
