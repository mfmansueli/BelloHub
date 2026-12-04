//
//  StorageUnavailableView.swift
//  BelloHub
//

import SwiftUI

/// Shown instead of the app when the vault could not be opened on this phone. It never offers to wipe anything: her
/// records may be intact and only unreachable for now. Try again opens the store again without a relaunch, and the
/// support address is there when it keeps failing (ENTRY-08). A Try again that still fails, or a mail link no app
/// takes, says so in a toast (toasts.md E12, E13): before, the spinner just stopped.
struct StorageUnavailableView: View {
    /// Nil where opening again cannot help (the bundled catalog of the setup did not load): then only support. Returns
    /// whether the store opened.
    var onRetry: (() async -> Bool)?

    @Environment(\.openURL) private var openURL
    @Environment(ToastService.self) private var toasts: ToastService?
    @State private var isRetrying = false

    var body: some View {
        // The address is visible too (the footnote), for an iPhone without a mail account.
        EmptyState(
            icon: .alert, title: "storage.unavailable.title", message: "storage.unavailable.message",
            actions: actions, footnote: Text(verbatim: SupportContact.email)
        )
        .accessibilityIdentifier("storage.unavailable")
        .centeredOnScreen(showsMist: false)
        .background(Palette.bg)
    }

    private var actions: [EmptyStateAction] {
        var actions: [EmptyStateAction] = []
        if let onRetry {
            actions.append(.primary(Text("bookingSetup.retry"), id: "storage.retryButton", isLoading: isRetrying) {
                Task { await retry(onRetry) }
            })
        }
        actions.append(.tertiary(Text("help.contact"), id: "storage.supportButton", action: writeToSupport))
        return actions
    }

    private func retry(_ onRetry: () async -> Bool) async {
        isRetrying = true
        let opened = await onRetry()
        isRetrying = false
        if !opened { toasts?.show(Self.stillClosedText, kind: .problem) }
    }

    private func writeToSupport() {
        let subject = String(interface: LocalizedStringResource("help.mail.supportSubject"))
        guard let url = SupportContact.mailURL(subject: subject) else {
            toasts?.show(SupportContact.mailFailedText, kind: .problem)
            return
        }
        openURL(url) { accepted in
            if !accepted { toasts?.show(SupportContact.mailFailedText, kind: .problem) }
        }
    }

    static var stillClosedText: String {
        String(interface: LocalizedStringResource(
            "toast.storage.stillClosed", defaultValue: "Still couldn't open your records"
        ))
    }
}

#Preview {
    StorageUnavailableView(onRetry: { false })
        .environment(ToastService())
        .toastHost()
}
