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
        VStack(spacing: Spacing.lg) {
            EmptyState(icon: .alert, title: "storage.unavailable.title", message: "storage.unavailable.message")
            if let onRetry {
                Button {
                    Task { await retry(onRetry) }
                } label: {
                    if isRetrying { ProgressView() } else { Text("bookingSetup.retry") }
                }
                .buttonStyle(.belloPrimary)
                .disabled(isRetrying)
                .accessibilityIdentifier("storage.retryButton")
            }
            VStack(spacing: Spacing.xs) {
                Button(action: writeToSupport) { Text("help.contact") }
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("storage.supportButton")
                // Visible too, for an iPhone without a mail account.
                Text(verbatim: SupportContact.email)
                    .font(Typography.footnote).foregroundStyle(Palette.ink2)
                    .textSelection(.enabled)
                    .environment(\.layoutDirection, .leftToRight)
            }
        }
        .padding(Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.bg)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("storage.unavailable")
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
