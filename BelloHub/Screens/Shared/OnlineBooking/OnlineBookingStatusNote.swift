//
//  OnlineBookingStatusNote.swift
//  BelloHub
//

import SwiftUI

/// What the booking page knows of her "Stop online booking" or "Allow online booking again" for one client: nothing
/// when it is there, "waiting" while the change waits for a connection, the failure with "Try again", or that without
/// a phone it only applies in the app. Shared by ClientEdit and NoShowHistory.
struct OnlineBookingStatusNote: View {
    let state: OnlineBookingSendState
    let onRetry: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        switch state {
        case .sent:
            EmptyView()
        case .waiting:
            note(icon: .clock, text: "onlineBooking.status.waiting")
        case .noPhone:
            note(icon: .info, text: "onlineBooking.status.noPhone")
        case .failed:
            let message = LocalizedStringResource("onlineBooking.status.failed").localized(in: locale)
            ErrorNotice(message: String(localized: message), actionTitle: "bookingSetup.retry", action: onRetry)
        }
    }

    private func note(icon: Icon, text: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: Spacing.sm) {
            Image(icon: icon).foregroundStyle(Palette.ink2).accessibilityHidden(true)
            Text(text).font(Typography.footnote).foregroundStyle(Palette.ink2)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack(spacing: Spacing.md) {
        OnlineBookingStatusNote(state: .waiting, onRetry: {})
        OnlineBookingStatusNote(state: .failed, onRetry: {})
        OnlineBookingStatusNote(state: .noPhone, onRetry: {})
    }
    .padding()
}
