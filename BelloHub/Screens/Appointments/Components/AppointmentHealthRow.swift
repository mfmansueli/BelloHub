//
//  AppointmentHealthRow.swift
//  BelloHub
//

import SwiftUI

/// The way into the client's Health and consents from the visit (9C), and whether a consent is still missing.
struct AppointmentHealthRow: View {
    let isConsentMissing: Bool
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            SettingsRow(
                icon: .shield, area: .clients, title: Text("health.title"),
                subtitle: isConsentMissing ? Text("preVisit.consent.none") : nil, showsChevron: true
            )
        }
        .buttonStyle(.plain)
        .belloCard()
        .accessibilityIdentifier("appointment.healthLink")
    }
}
