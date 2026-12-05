//
//  ClientRecordSheet.swift
//  BelloHub
//

import SwiftUI

/// A client's record over a screen that must stay as it is (the visit just saved), closed back to it.
struct ClientRecordSheet: View {
    let clientID: UUID
    var section = ClientRecordSection.history
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ClientRecordScreen(clientID: clientID, section: section)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .close) { dismiss() }
                            .accessibilityIdentifier("clientRecordSheet.close")
                    }
                }
        }
        .toastHost(inPresentation: true)
    }
}
