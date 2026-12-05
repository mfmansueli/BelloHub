//
//  PaywallSheet.swift
//  BelloHub
//

import SwiftUI

/// The one Pro screen (`PlanView`, D178) as a sheet, opened from a door: the registration limit (D42) by the new-client
/// sheet, an import or a booking to approve; her own forms (`FormsProSheet`); "See plans" on Clients and Home. It owns
/// its navigation stack, so the system close button and the legal links work inside the sheet. A plan bought or
/// restored here closes it by itself (SET-07), so the presenter's `onDismiss` carries on with what she was doing: the
/// new client is saved, the rest of the import goes in, the request is approved, the form is made or sent. After a
/// purchase the welcome has already said it, so only a restore leaves a toast on the screen beneath.
struct PaywallSheet: View {
    var door = PlanDoor.registrationLimit

    @Environment(\.dismiss) private var dismiss
    @Environment(ToastService.self) private var toasts: ToastService?

    var body: some View {
        NavigationStack {
            PlanView(door: door) { welcomed in
                if !welcomed {
                    toasts?.showOnReturn(String(interface: LocalizedStringResource(
                        "toast.plan.active", defaultValue: "Your plan is active"
                    )))
                }
                dismiss()
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("paywall.closeButton")
                        .keyboardShortcut(.cancelAction)
                }
            }
        }
        // I38: a toast lands on the screen beneath.
        .toastHost(inPresentation: true)
    }
}

#if DEBUG
#Preview {
    PaywallSheet()
        .environment(SubscriptionService.preview())
}
#endif
