//
//  PlanView.swift
//  BelloHub
//

import SwiftUI

/// 7.3 Plan, from More, and the paywall (D42) when `mode` is `.paywall`. Reads the subscription Service from the
/// environment and hands it to `PlanContentView`, which owns the ViewModel.
struct PlanView: View {
    let mode: PlanViewModel.Mode

    @Environment(SubscriptionService.self) private var subscription
    @Environment(ClientRegistrationService.self) private var registration: ClientRegistrationService?
    @Environment(ToastService.self) private var toasts

    var body: some View {
        PlanContentView(subscription: subscription, mode: mode, registrations: registration?.usage, toasts: toasts)
            .task { await registration?.refreshUsage() }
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
