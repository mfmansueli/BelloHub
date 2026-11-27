//
//  PagePublishActions.swift
//  BelloHub
//

import Foundation

/// Go online, Try again (a failed publish) and Take page offline as her buttons run them on Booking page and Share
/// your link (docs/plans/toasts.md S17). The card already shows the new state in place, so the result is said to
/// VoiceOver only, with the success haptic, and only once the server answered: a failure stays on the card's notice.
@MainActor
struct PagePublishActions {
    let publishing: PublishingService
    let toasts: ToastService?

    /// Fire-and-forget for the button.
    func goOnline() {
        Task { await goOnlineAsync() }
    }

    func goOnlineAsync() async {
        await publishing.goOnlineAsync()
        announceIfOnline()
    }

    /// Fire-and-forget for the failure notice's button.
    func retry() {
        Task { await retryAsync() }
    }

    func retryAsync() async {
        await publishing.retryAsync()
        announceIfOnline()
    }

    /// Fire-and-forget for the confirmation dialog.
    func stop() {
        Task { await stopAsync() }
    }

    func stopAsync() async {
        guard await publishing.stop() else { return }
        toasts?.announce(BookingSettingsToast.pageOffline.message, haptic: true)
    }

    // MARK: - Private

    /// Online or paused is a page clients reach; an error, a block or a publish still running is not a result yet.
    private func announceIfOnline() {
        switch publishing.state {
        case .online, .paused: toasts?.announce(BookingSettingsToast.pageOnline.message, haptic: true)
        case .notOnline, .publishing, .stopped, .blocked, .error: break
        }
    }
}
