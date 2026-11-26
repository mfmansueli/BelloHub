//
//  IncidentView.swift
//  BelloHub
//

import SwiftUI

/// 4.9 Incident, presented as `RecordSheet.incident`. It reads the vault from the environment and hands it to
/// `IncidentContentView`, which owns the ViewModel. With notifications allowed, "Follow up with the client" also
/// rings tomorrow morning (the check-in reminder of the Saved step, generic on the lock screen).
struct IncidentView: View {
    let clientID: UUID
    let appointmentID: UUID?
    let recordID: UUID?
    /// Started from a client's check-in (FT-10).
    let prefill: IncidentPrefill?
    @Environment(VaultService.self) private var vault
    @Environment(NotificationService.self) private var notifications: NotificationService?
    @Environment(PermissionService.self) private var permissions: PermissionService?
    @Environment(\.locale) private var locale

    init(clientID: UUID, appointmentID: UUID?, recordID: UUID? = nil, prefill: IncidentPrefill? = nil) {
        self.clientID = clientID
        self.appointmentID = appointmentID
        self.recordID = recordID
        self.prefill = prefill
    }

    var body: some View {
        IncidentContentView(clientID: clientID, appointmentID: appointmentID, recordID: recordID, prefill: prefill,
                            vault: vault, locale: locale, remind: remind)
    }

    private var remind: (@MainActor (UUID, UUID) async -> Void)? {
        guard let notifications, permissions?.status(of: .notifications) == .granted else { return nil }
        return { clientID, incidentID in
            await notifications.remindToCheckIn(clientID: clientID, incidentID: incidentID)
        }
    }
}
