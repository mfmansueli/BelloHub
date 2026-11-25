//
//  BookingActivityCards.swift
//  BelloHub
//

import SwiftUI

/// The "Booking activity" section of Alerts: what her clients did through the link since she last looked. Opening one
/// marks it seen; "Mark all as seen" clears the section (HOME-INBOX-10).
struct BookingActivityCards: View {
    let activity: BookingActivity
    let formatters: Formatters
    let onSeen: (String) -> Void
    let onAllSeen: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            SectionHeader(title: "alerts.section.activity")
            Spacer(minLength: Spacing.sm)
            Button(action: onAllSeen) {
                Text("alerts.activity.allSeen").font(Typography.metaStrong).foregroundStyle(Palette.roseText)
                    .frame(minHeight: Spacing.touchTarget)
            }
            .accessibilityIdentifier("alerts.activity.allSeen")
        }
        .motionRow()
        ForEach(activity.items) { item in card(item).motionRow() }
        if activity.moreCount > 0 {
            Text(LocalizedStringResource(
                "alerts.activity.more", defaultValue: "And \(activity.moreCount) more in your calendar."
            ).localized(in: locale))
            .font(Typography.footnote).foregroundStyle(Palette.ink2)
            .motionRow()
        }
    }

    private func card(_ item: BookingActivity.Item) -> some View {
        AlertCard(
            icon: icon(item.kind), tone: item.kind == .cancelled || item.kind == .late ? .peach : .sage,
            title: Text(message(item).localized(in: locale)),
            message: Text(verbatim: "\(formatters.weekdayDayMonth(item.startsAt)), \(formatters.time(item.startsAt))"),
            identifier: "alerts.activity.\(item.id)"
        ) {
            if let visitID = item.visitID {
                NavigationLink(value: AgendaRoute.appointment(id: visitID)) { Text("home.next.open") }
                    .buttonStyle(.belloSecondary)
                    .simultaneousGesture(TapGesture().onEnded { onSeen(item.id) })
                    .accessibilityIdentifier("alerts.activity.\(item.id).action")
            } else {
                Button { onSeen(item.id) } label: { Text("alerts.mailbox.imported.done") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("alerts.activity.\(item.id).action")
            }
        }
    }

    private func icon(_ kind: BookingActivity.Kind) -> Icon {
        switch kind {
        case .booked, .confirmed: .calendar
        case .cancelled: .alert
        case .moved: .repeatArrows
        case .late: .clock
        }
    }

    private func message(_ item: BookingActivity.Item) -> LocalizedStringResource {
        let who = BidiIsolate.wrap(item.clientName)
        switch item.kind {
        case .booked: return LocalizedStringResource("alerts.activity.booked", defaultValue: "\(who) booked online")
        case .cancelled:
            return LocalizedStringResource("alerts.activity.cancelled", defaultValue: "\(who) cancelled")
        case .moved: return LocalizedStringResource("alerts.activity.moved", defaultValue: "\(who) moved the visit")
        case .confirmed:
            return LocalizedStringResource("alerts.activity.confirmed", defaultValue: "\(who) confirmed")
        case .late: return LocalizedStringResource("alerts.activity.late", defaultValue: "\(who) is running late")
        }
    }
}
