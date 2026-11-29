//
//  CalendarDayOffView.swift
//  BelloHub
//

import SwiftUI

/// A day she does not work: neutral (a day off is not good or bad news, so no green), no empty grid under it, and the
/// two ways on: "Book anyway" for the client she fits in on her day off, and a link to the days she works (More ›
/// Availability), because that is where a day off is changed (D118). A day she closed on its own (a holiday, a
/// vacation) says so and links to the same screen. When the day has visits, the view shrinks to a card above them.
struct CalendarDayOffView: View {
    enum Reason {
        /// A weekday her hours do not cover.
        case weekday
        /// A date she closed (`AvailabilitySettings.daysOff`).
        case closedDate
    }

    let reason: Reason
    /// A card above the day's visits instead of the whole page.
    let isCompact: Bool
    let onBookAnyway: () -> Void
    let onChangeHours: () -> Void

    private var title: LocalizedStringKey {
        reason == .weekday ? "calendar.dayOff.title" : "calendar.closed.dayOff"
    }

    private var changeTitle: LocalizedStringKey {
        reason == .weekday ? "calendar.dayOff.changeHours" : "calendar.dayOff.changeDaysOff"
    }

    var body: some View {
        if isCompact { compact } else { full }
    }

    /// The whole page: the app's one empty state, with its neutral tile, so its buttons have the widths and gaps of
    /// every other empty state. Book anyway stays secondary: fitting a client in on a day off is allowed, not urged.
    private var full: some View {
        EmptyState(
            icon: .moon, title: Text(title), message: Text("calendar.dayOff.message"), artwork: .neutral,
            actions: [
                .secondary(Text("calendar.dayOff.bookAnyway"), id: "calendar.dayOff.bookAnyway", action: onBookAnyway),
                .tertiary(Text(changeTitle), id: "calendar.dayOff.changeHours", action: onChangeHours)
            ]
        )
        .accessibilityIdentifier("calendar.dayOff")
    }

    private var compact: some View {
        HStack(alignment: .top, spacing: Spacing.row) {
            IconTile(icon: .moon, tint: .neutral)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(title).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("calendar.dayOff.message").font(Typography.meta).foregroundStyle(Palette.ink2)
                changeButton
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(Spacing.md)
        .belloCard()
        .padding(.horizontal, Spacing.gutter)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("calendar.dayOff")
    }

    private var changeButton: some View {
        Button(action: onChangeHours) { Text(changeTitle) }
            .buttonStyle(.belloLink)
            .accessibilityIdentifier("calendar.dayOff.changeHours")
    }
}
