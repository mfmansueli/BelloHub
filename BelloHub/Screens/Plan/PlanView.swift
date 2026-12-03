//
//  PlanView.swift
//  BelloHub
//

import SwiftUI

/// 7.3 Plan, from More, and the paywall (D42) when `mode` is `.paywall`. Reads the subscription Service from the
/// environment and hands it to `PlanContentView`, which owns the ViewModel.
struct PlanView: View {
    let mode: PlanViewModel.Mode
    /// Why it opened, when a form asked for Pro.
    var intro: PlanIntro?

    @Environment(SubscriptionService.self) private var subscription
    @Environment(ClientRegistrationService.self) private var registration: ClientRegistrationService?
    @Environment(ToastService.self) private var toasts
    /// For the new clients waiting for the plan (D61, `HeldNewClients`); missing in previews.
    @Environment(BookingSyncService.self) private var inbox: BookingSyncService?
    @Environment(AgendaDigestService.self) private var digest: AgendaDigestService?
    @Environment(ProfileService.self) private var profile: ProfileService?

    var body: some View {
        PlanContentView(
            subscription: subscription, mode: mode, intro: intro, registrations: registration?.usage, held: held,
            term: profile?.clientTerm ?? .client, toasts: toasts
        )
        .task { await registration?.refreshUsage() }
    }

    private var held: HeldNewClients? {
        HeldNewClientsSource(inbox: inbox, digest: digest, registration: registration, subscription: subscription)
            .read(settings: CalendarSettings(profile: profile?.profile), now: Date())
    }
}

#if DEBUG
#Preview("Plan") {
    NavigationStack { PlanView(mode: .plan) }
        .environment(SubscriptionService.preview())
        .environment(ToastService())
}

#Preview("Paywall") {
    NavigationStack { PlanView(mode: .paywall) }
        .environment(SubscriptionService.preview())
        .environment(ToastService())
}
#endif
