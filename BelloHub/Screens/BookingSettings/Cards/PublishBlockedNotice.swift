//
//  PublishBlockedNotice.swift
//  BelloHub
//

import SwiftUI

/// The notice for a live page that takes no bookings because of something only she can fix: why, and the door to the
/// screen that fixes it. Shared by the booking page settings and Share your link (both live on the More stack, which
/// owns the `MoreRoute` destinations).
struct PublishBlockedNotice: View {
    let reason: PublishFailure

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ErrorNotice(message: PublishStatusText.blocked(reason).resolved(in: locale))
            if reason == .needsService {
                NavigationLink(value: MoreRoute.services) { Text("services.title") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("bookingSettings.blocked.servicesButton")
            }
        }
    }
}

#Preview {
    NavigationStack {
        PublishBlockedNotice(reason: .needsService)
            .padding()
    }
}
