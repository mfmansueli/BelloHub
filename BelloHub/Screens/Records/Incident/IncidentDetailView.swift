//
//  IncidentDetailView.swift
//  BelloHub
//

import SwiftUI

/// A saved incident, presented as `RecordSheet.incidentDetail`. It reads the vault from the environment and hands it
/// to `IncidentDetailContentView`, which owns the ViewModel. "Follow up" moves the check-in reminder with it
/// (JOURNEY-14): on sets it, with notifications allowed; off takes it back.
struct IncidentDetailView: View {
    let clientID: UUID
    let incidentID: UUID
    @Environment(VaultService.self) private var vault
    @Environment(NotificationService.self) private var notifications: NotificationService?
    @Environment(PermissionService.self) private var permissions: PermissionService?
    @Environment(ToastService.self) private var toasts: ToastService?

    var body: some View {
        IncidentDetailContentView(
            clientID: clientID, incidentID: incidentID, vault: vault, remind: remind, cancelReminder: cancelReminder,
            toasts: toasts
        )
    }

    private var remind: (@MainActor (UUID, UUID) async -> Void)? {
        guard let notifications, permissions?.status(of: .notifications) == .granted else { return nil }
        return { clientID, incidentID in
            await notifications.remindToCheckIn(clientID: clientID, incidentID: incidentID)
        }
    }

    private var cancelReminder: (@MainActor (UUID) async -> Void)? {
        guard let notifications else { return nil }
        return { clientID in await notifications.cancelCheckIn(clientID: clientID) }
    }
}
