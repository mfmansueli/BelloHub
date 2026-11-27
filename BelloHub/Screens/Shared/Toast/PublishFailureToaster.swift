//
//  PublishFailureToaster.swift
//  BelloHub
//

import SwiftUI

/// S69 (docs/plans/toasts.md): a change she made on a settings or catalog screen (a service, an add-on, a credential,
/// her hours, a policy, the address, WhatsApp) republishes her booking page a moment later. When that publish fails,
/// only Booking settings and Share your link used to say it, so on every other screen the page silently kept the old
/// version. This observer says it once, wherever she is, with Try again; it stays quiet for a background republish
/// (`PublishChangeFailures` counts only a publish that carried her change) and on the two screens
/// that already show the failure in place (`publishFailureShownInPlace()`).
///
/// A screen-level observer, not a service call: a toast answers her own action, and services never raise one.
struct PublishFailureToaster: ViewModifier {
    @Environment(PublishingService.self) private var publishing: PublishingService?
    @Environment(ToastService.self) private var toasts

    func body(content: Content) -> some View {
        content.onChange(of: publishing?.changeFailures.latestID) { _, id in
            guard id != nil, let publishing, publishing.changeFailures.inPlaceViewers == 0 else { return }
            // A result of work that ran in the background: it waits behind a toast with a button instead of taking
            // its place (an Undo she may still want).
            toasts.showResult(
                Self.message, kind: .problem,
                action: ToastAction(.tryAgain) { publishing.retry() }
            )
        }
    }

    static var message: String {
        String(interface: LocalizedStringResource(
            "toast.publishing.pageNotUpdated", defaultValue: "Couldn't update your booking page"
        ))
    }
}

/// Marks a screen that shows a publish failure in place, so the toaster does not say it twice.
private struct PublishFailureShownInPlace: ViewModifier {
    @Environment(PublishingService.self) private var publishing: PublishingService?

    func body(content: Content) -> some View {
        content
            .onAppear { publishing?.changeFailures.shownInPlace(true) }
            .onDisappear { publishing?.changeFailures.shownInPlace(false) }
    }
}

extension View {
    /// The one S69 observer, on the app's stage (`RootView`).
    func publishFailureToaster() -> some View {
        modifier(PublishFailureToaster())
    }

    /// On a screen that already shows a publish failure in place (Booking settings, Share your link).
    func publishFailureShownInPlace() -> some View {
        modifier(PublishFailureShownInPlace())
    }
}
