//
//  RegistrationCounterLine.swift
//  BelloHub
//

import SwiftUI

/// The compact free-registration counter at the top of the Clients list (FT-12, D42): "7 of 10 free registrations
/// used" with "See plans", which opens Plan as a sheet. Shown from the first registration until there is a plan
/// (`RegistrationNudge.showsClientsLine`, asked by the list, which draws no row for it otherwise). The counter reuses
/// the one wording of Plan, More and New client.
struct RegistrationCounterLine: View {
    let usage: RegistrationUsage
    @Environment(\.locale) private var locale
    @State private var showsPlan = false

    var body: some View {
        // Side by side with the button at the end, stacked in place when they do not fit (`FittingRow`).
        FittingRow(spacing: Spacing.sm, spreads: true) {
            counter
            button
        }
        .padding(.horizontal, Spacing.gutter)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clients.registrationLine")
        .belloSheet(isPresented: $showsPlan) { PaywallSheet(mode: .plan).environment(\.isOnMist, false) }
    }

    private var counter: some View {
        Text(RegistrationLimitNote.counter(usage).localized(in: locale))
            .font(Typography.footnoteStrong).foregroundStyle(Palette.ink2)
            .fixedSize(horizontal: false, vertical: true)
            .motionNumber(usage.used)
            .accessibilityIdentifier("clients.registrationLine.counter")
    }

    private var button: some View {
        Button { showsPlan = true } label: { Text("registration.nudge.seePlans") }
            .buttonStyle(.belloLink)
            .fixedSize()
            .accessibilityIdentifier("clients.registrationLine.plansButton")
    }
}
