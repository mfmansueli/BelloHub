//
//  SyncNoticeLine.swift
//  BelloHub
//

import SwiftUI

/// A `SyncNotice` as its level shows it (D125): offline and "changes waiting" are status lines (no amber pill: offline
/// is a normal state of her app and it never blocks), the page out of date is an action line that opens Booking
/// page. Home and Calendar put it in their one place for notices, after what weighs more.
struct SyncNoticeLine: View {
    let notice: SyncNotice
    let onOpenBookingPage: () -> Void

    var body: some View {
        switch notice {
        case .offline:
            StatusLine(text: Text("syncNotice.offline"), icon: .wifiSlash)
                .accessibilityIdentifier("syncNotice.offline")
        case .waiting:
            StatusLine(text: Text("syncNotice.waiting"), icon: .clock)
                .accessibilityIdentifier("syncNotice.waiting")
        case .pageOutOfDate:
            ActionLine(
                text: Text("syncNotice.pageOutOfDate"), tone: .attention, identifier: "syncNotice.pageOutOfDate",
                action: onOpenBookingPage
            )
        }
    }
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.md) {
        SyncNoticeLine(notice: .offline) {}
        SyncNoticeLine(notice: .waiting) {}
        SyncNoticeLine(notice: .pageOutOfDate) {}
    }
    .padding()
    .background(Palette.bg)
}
#endif
