//
//  QuickAccessViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// The quick access sheet's state: copying her booking link, with "Copied" for a moment after, and putting her page
/// online from the link card. Opening a screen is navigation and stays in the View.
///
/// The sheet owns this model with a plain `@State` (it has no parameters), so the shared toast and publishing
/// services come with each action from the sheet's environment.
@MainActor
@Observable
final class QuickAccessViewModel {
    private(set) var copiedLink = false
    /// I40: her link and hours could not be read; the card says so, with Try again, instead of looking unset.
    private(set) var loadFailed = false

    private let clipboard: any ClipboardWriting
    private let copiedDuration: Duration
    private var copiedTask: Task<Void, Never>?

    init(clipboard: any ClipboardWriting = SystemClipboard(), copiedDuration: Duration = .seconds(2)) {
        self.clipboard = clipboard
        self.copiedDuration = copiedDuration
    }

    // MARK: - Link

    /// Puts the full address on the clipboard, ready to paste in a chat or a bio. The button says "Copied" in place;
    /// VoiceOver hears it, with the success haptic it lacked (TS-04, I34).
    func copy(_ link: BookingLink, toasts: ToastService? = nil) {
        clipboard.write(link.url.absoluteString)
        copiedLink = true
        toasts?.announce(
            String(interface: LocalizedStringResource("toast.quickAccess.linkCopied", defaultValue: "Link copied")),
            haptic: true
        )
        copiedTask?.cancel()
        copiedTask = Task { [copiedDuration] in
            try? await Task.sleep(for: copiedDuration)
            guard !Task.isCancelled else { return }
            copiedLink = false
        }
    }

    // MARK: - Loading

    func load(_ bookingSetup: BookingSetupService, timeZoneID: String) {
        Task { await loadAsync(bookingSetup, timeZoneID: timeZoneID) }
    }

    func loadAsync(_ bookingSetup: BookingSetupService, timeZoneID: String) async {
        do {
            try await bookingSetup.load(timeZoneID: timeZoneID)
            loadFailed = false
        } catch {
            loadFailed = true
        }
    }

    // MARK: - Going online

    func goOnline(_ publishing: PublishingService, toasts: ToastService?) {
        Task { await goOnlineAsync(publishing, toasts: toasts) }
    }

    /// I35: the card's status line shows a page that went online, so VoiceOver hears it; a failure is a toast with
    /// Try again, because a first publish that failed reads on the card like a page that was never online.
    func goOnlineAsync(_ publishing: PublishingService, toasts: ToastService?) async {
        await publishing.goOnlineAsync()
        switch publishing.state {
        case .online, .paused:
            toasts?.announce(
                String(interface: LocalizedStringResource(
                    "toast.quickAccess.online", defaultValue: "Your booking page is online"
                )),
                haptic: true
            )
        case .error:
            toasts?.show(
                String(interface: LocalizedStringResource(
                    "toast.quickAccess.onlineFailed", defaultValue: "Couldn't put your booking page online"
                )),
                kind: .problem,
                action: ToastAction(.tryAgain) { [weak self] in self?.goOnline(publishing, toasts: toasts) }
            )
        case .notOnline, .publishing, .stopped, .blocked:
            // Blocked says why on the card (no service on); the others are no answer to this tap.
            break
        }
    }
}
