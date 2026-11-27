//
//  PaywallSheet.swift
//  BelloHub
//

import SwiftUI

/// Shown when the gate says `needsSubscription` (D42): the Plan screen (7.3) opened as a sheet in its paywall form
/// (ASSUMPTION-20), with the headline that explains the limit and the reminder that existing clients, appointments
/// and records stay available. The new-client sheet and the import flow present it; it owns its navigation stack so
/// the close button and the legal links work inside the sheet. A plan bought or restored here closes it by itself
/// (SET-07), so the presenter's `onDismiss` carries on with what she was doing: the new client is saved, the rest
/// of the import goes in, the request is approved.
struct PaywallSheet: View {
    /// `.plan` when she opened it herself (FT-12: "See plans" on Clients or Home), `.paywall` from the gate.
    var mode: PlanViewModel.Mode = .paywall

    @Environment(\.dismiss) private var dismiss
    @Environment(SubscriptionService.self) private var subscription
    @Environment(ToastService.self) private var toasts: ToastService?

    var body: some View {
        NavigationStack {
            PlanView(mode: mode)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button { dismiss() } label: { Text("common.close") }
                            .accessibilityIdentifier("paywall.closeButton")
                            .keyboardShortcut(.cancelAction)
                    }
                }
        }
        .presentationBackground(Palette.bg)
        // I38: the sheet closes by itself after a purchase or a restore; the toast lands on the screen beneath.
        .toastHost(inPresentation: true)
        .onChange(of: subscription.hasActivePlan) { _, active in
            guard active else { return }
            toasts?.showOnReturn(String(interface: LocalizedStringResource(
                "toast.plan.active", defaultValue: "Your plan is active"
            )))
            dismiss()
        }
    }
}

#if DEBUG
#Preview {
    PaywallSheet()
        .environment(SubscriptionService.preview())
}
#endif
