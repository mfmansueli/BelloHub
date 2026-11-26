//
//  NotificationOfferSection.swift
//  BelloHub
//

import SwiftUI

/// The notification offer on the booking page screens (6.7, 6.8; ENTRY-02): once her page is online and the system
/// was never asked, so the first online booking request does not arrive without a sound. A card with the same words
/// as Home's offer; the system dialog shows only when she taps it, and her visit reminders are scheduled at once when
/// she agrees. Nothing shows without the permission service (previews) or after the system asked.
struct NotificationOfferSection: View {
    let isPageLive: Bool
    /// `bookingSettings.notificationOffer`: the card; its button adds `.button`.
    let identifier: String

    @Environment(PermissionService.self) private var permissions: PermissionService?
    @Environment(NotificationService.self) private var notifications: NotificationService?
    @Environment(ToastService.self) private var toasts: ToastService?

    private var shows: Bool {
        guard let permissions else { return false }
        return NotificationOffer.shows(
            undecided: permissions.status(of: .notifications) == .notDetermined, hasUpcomingVisit: false,
            isPageLive: isPageLive
        )
    }

    var body: some View {
        Group {
            if shows {
                NotificationOfferCard(buttonIdentifier: "\(identifier).button", onTurnOn: turnOn)
                    .belloCard()
                    .accessibilityElement(children: .contain)
                    .accessibilityIdentifier(identifier)
            }
        }
        .task { await permissions?.refresh() }
    }

    /// I31: a no makes the card leave; a toast says notifications are off, with Settings.
    private func turnOn() {
        Task {
            guard let permissions else { return }
            guard await permissions.request(.notifications) == .granted else {
                toasts?.show(
                    String(interface: LocalizedStringResource(
                        "toast.home.notificationsOff", defaultValue: "Notifications are off"
                    )),
                    kind: .problem, feedback: .needsAttention,
                    action: ToastAction(.settings) { SystemSettingsOpener().openSettings() }
                )
                return
            }
            await notifications?.reschedule()
        }
    }
}
