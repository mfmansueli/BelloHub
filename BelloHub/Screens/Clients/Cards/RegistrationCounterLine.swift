//
//  RegistrationCounterLine.swift
//  BelloHub
//

import SwiftUI

/// The compact free-registration counter at the top of the Clients list (FT-12, D42): "7 of 10 free registrations
/// used" with "See plans", which opens Plan as a sheet. Shown from the first registration until there is a plan
/// (`RegistrationNudge.showsClientsLine`); otherwise it is nothing, so the list has no empty row. The counter reuses
/// the one wording of Plan, More and New client.
struct RegistrationCounterLine: View {
    /// Nil in previews and tests without a registration gate: the line never shows there.
    @Environment(ClientRegistrationService.self) private var registration: ClientRegistrationService?
    @Environment(SubscriptionService.self) private var subscription: SubscriptionService?
    @Environment(\.locale) private var locale
    @State private var showsPlan = false

    var body: some View {
        if let usage {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Spacing.sm) {
                    counter(usage)
                    Spacer(minLength: Spacing.sm)
                    button
                }
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    counter(usage)
                    button
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("clients.registrationLine")
            .belloSheet(isPresented: $showsPlan) { PaywallSheet(mode: .plan) }
        }
    }

    /// The usage while the line shows: from the first registration, never with a plan or before the plan is known.
    private var usage: RegistrationUsage? {
        guard let registration, let subscription,
              RegistrationNudge.showsClientsLine(registration.usage, planKnown: subscription.knowsPlan)
        else { return nil }
        return registration.usage
    }

    private func counter(_ usage: RegistrationUsage) -> some View {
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
