//
//  PublishFailureNotice.swift
//  BelloHub
//

import SwiftUI

/// The notice for a page that could not be published: what failed, whether the page already online keeps working, and
/// "Try again" when trying again can help. Shared by the booking page settings and Share your link. While the page
/// already online keeps working and the app retries by itself it is an action line (level 2); with no page yet, or a
/// failure waiting will not fix, it is the card (level 3). The rule is `BookingPageNotices.level` (D125).
struct PublishFailureNotice: View {
    let failure: PublishFailure
    let wasOnline: Bool
    let identifier: String
    let onRetry: () -> Void

    @Environment(\.locale) private var locale

    private var message: String {
        PublishStatusText.failure(failure, wasOnline: wasOnline).resolved(in: locale)
    }

    var body: some View {
        if BookingPageNotices.level(of: failure, wasOnline: wasOnline) == .action {
            ActionLine(
                text: Text(verbatim: message), tone: .attention, actionTitle: Text("bookingSetup.retry"),
                identifier: identifier, action: onRetry
            )
        } else {
            ErrorNotice(
                message: message,
                actionTitle: PublishStatusText.offersRetry(failure) ? "bookingSetup.retry" : nil,
                action: PublishStatusText.offersRetry(failure) ? onRetry : nil
            )
            .accessibilityIdentifier(identifier)
        }
    }
}

#Preview {
    VStack {
        PublishFailureNotice(failure: .offline, wasOnline: true, identifier: "preview.live", onRetry: {})
        PublishFailureNotice(failure: .offline, wasOnline: false, identifier: "preview.first", onRetry: {})
    }
    .padding()
}
