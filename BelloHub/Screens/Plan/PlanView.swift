//
//  PlanView.swift
//  BelloHub
//

import SwiftUI

/// 7.3 Plan: the one Pro screen for every door (D178): More › Your plan, and the sheet the registration limit, an
/// import, a booking to approve and her own forms open (`PaywallSheet`). Reads the Services from the environment and
/// hands them to `PlanContentView`, which owns the ViewModel.
struct PlanView: View {
    let door: PlanDoor
    /// Called once a plan runs and nothing is left to show (`PlanViewModel.isSettled`); `welcomed` is true when she
    /// has just seen the welcome. A sheet closes here.
    var onSettled: ((_ welcomed: Bool) -> Void)?

    @Environment(SubscriptionService.self) private var subscription
    @Environment(ClientRegistrationService.self) private var registration: ClientRegistrationService?
    @Environment(ToastService.self) private var toasts
    /// For the new clients waiting for the plan (D61, `HeldNewClients`); missing in previews.
    @Environment(BookingSyncService.self) private var inbox: BookingSyncService?
    @Environment(AgendaDigestService.self) private var digest: AgendaDigestService?
    @Environment(ProfileService.self) private var profile: ProfileService?

    var body: some View {
        PlanContentView(
            subscription: subscription, door: door, registrations: registration?.usage, held: held,
            term: profile?.clientTerm ?? .client, businessName: profile?.profile?.businessName, toasts: toasts,
            onSettled: onSettled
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
    NavigationStack { PlanView(door: .plan) }
        .environment(SubscriptionService.preview())
        .environment(ToastService())
}

#Preview("Forms") {
    NavigationStack { PlanView(door: .forms) }
        .environment(SubscriptionService.preview())
        .environment(ToastService())
}

#Preview("Member") {
    NavigationStack { PlanView(door: .plan) }
        .environment(SubscriptionService.preview(hasPlan: true))
        .environment(ToastService())
}
#endif
