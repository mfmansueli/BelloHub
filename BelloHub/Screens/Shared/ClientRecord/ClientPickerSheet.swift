//
//  ClientPickerSheet.swift
//  BelloHub
//

import SwiftUI

/// "Register visit" from Home: she picks the client (search by name, tag or phone, the client list's own rule), then
/// the visit form opens for her with no booking, as a walk-in or an earlier visit written now. Archived clients are
/// not offered. Reads the clients `AgendaDigestService` already holds; nothing clinical is shown or searched.
/// "New client" sits on top of the list and in the empty state (CLI-19): a first-time walk-in is added without
/// leaving the flow, and saving her picks her. The ones she saw last come first under "Recent" (CV-EN2,
/// `RecentClients`), above everyone.
struct ClientPickerSheet: View {
    /// Home's "Register visit" asks "Who is it for?" (FD-47, board CV-EN2); the other callers keep "Choose client".
    var title: LocalizedStringResource = "clientPicker.title"
    let onPick: (Client) -> Void
    @Environment(AgendaDigestService.self) private var digest
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ClientPickerList(recentIDs: recentIDs) { client in
                dismiss()
                onPick(client)
            }
            .navigationTitle(Text(title))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel) { dismiss() }
                        .accessibilityIdentifier("clientPicker.cancelButton")
                        .keyboardShortcut(.cancelAction)
                }
            }
        }
        // "Added · pick from the list" shows here, over the list she picks from (C23).
        .toastHost(inPresentation: true)
        .presentationDetents([.large])
    }

    private var recentIDs: [UUID] {
        RecentClients.pick(clients: digest.clients, appointments: digest.appointments, now: Date()).map(\.id)
    }
}
