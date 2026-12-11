//
//  FailureNotice.swift
//  BelloHub
//

import SwiftUI

/// A save, a read or a send that failed (More canvas R8, D275): one level-3 notice (D125, `ErrorNotice`) with "Try
/// again", in the screen's one notice slot, next to what failed. It replaces the system alert for a failure; an alert
/// that names something or confirms something stays native. The message is the ViewModel's words, never an SDK's.
struct FailureNotice: View {
    let message: String
    /// Runs what failed again; nil when there is nothing to retry (the notice then only informs).
    var retry: (() -> Void)?

    var body: some View {
        ErrorNotice(message: message, actionTitle: retry == nil ? nil : "common.tryAgain", action: retry)
    }
}

extension View {
    /// A failure on a screen with no notice slot of its own: the notice pinned under the top bar while `message`
    /// is there, instead of a system alert.
    func failureNotice(_ message: String?, identifier: String, retry: (() -> Void)? = nil) -> some View {
        safeAreaInset(edge: .top, spacing: 0) {
            if let message {
                FailureNotice(message: message, retry: retry)
                    .accessibilityIdentifier(identifier)
                    .padding(.horizontal, Spacing.gutter)
                    .padding(.vertical, Spacing.sm)
            }
        }
    }
}

#if DEBUG
#Preview {
    FailureNotice(message: "We could not save this change. Check the connection.") {}
        .padding()
        .background(Palette.bg)
}
#endif
