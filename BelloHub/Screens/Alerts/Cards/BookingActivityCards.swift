//
//  BookingActivityCards.swift
//  BelloHub
//

import SwiftUI

/// The "Booking activity" section of Alerts: what her clients did through the link since she last looked. Opening one
/// marks it seen; "Mark all as seen" clears the section (HOME-INBOX-10). "Running late" has Reply, a cancellation
/// Offer the time (when somebody waits) or Message (HOME-07); a booking at her no-show limit Start the count again
/// (JOURNEY-07).
struct BookingActivityCards: View {
    let activity: BookingActivity
    let formatters: Formatters
    /// Somebody is on the waitlist: a canceled time can go to them.
    var hasWaitlist = false
    let onSeen: (String) -> Void
    let onAllSeen: () -> Void
    /// Opens 3.6 MessageClient about the visit.
    var onMessage: (UUID) -> Void = { _ in }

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
            icon: icon(item.kind),
            tone: item.kind == .cancelled || item.kind == .late || item.atNoShowLimit ? .peach : .sage,
            title: Text(message(item).localized(in: locale)),
            message: Text(spoken: when(item), locale: locale),
            identifier: "alerts.activity.\(item.id)"
        ) {
            if let followUp = BookingActivity.followUp(for: item, hasWaitlist: hasWaitlist) {
                MailboxButtonPair {
                    openOrDone(item)
                } trailing: {
                    followUpButton(followUp, item: item)
                }
            } else {
                openOrDone(item)
            }
        }
    }

    /// The visit's time; a move says where it came from when this iPhone knew it (JOURNEY-19).
    private func when(_ item: BookingActivity.Item) -> String {
        let new = "\(formatters.weekdayDayMonth(item.startsAt)), \(formatters.time(item.startsAt))"
        guard let old = item.movedFrom else { return new }
        let from = "\(formatters.weekdayDayMonth(old)), \(formatters.time(old))"
        return String(localized: LocalizedStringResource(
            "alerts.activity.movedFromTo", defaultValue: "\(from) → \(new)"
        ).localized(in: locale))
    }

    @ViewBuilder
    private func openOrDone(_ item: BookingActivity.Item) -> some View {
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

    /// Acting on a change is looking at it: the card leaves the section.
    @ViewBuilder
    private func followUpButton(_ followUp: BookingActivity.FollowUp, item: BookingActivity.Item) -> some View {
        switch followUp {
        case .reply(let visitID), .message(let visitID):
            Button {
                onSeen(item.id)
                onMessage(visitID)
            } label: {
                Text(followUp == .reply(visitID: visitID) ? "alerts.activity.reply" : "alerts.activity.message")
            }
            .buttonStyle(.belloSecondary)
            .accessibilityIdentifier("alerts.activity.\(item.id).followUp")
        case .offerTime:
            NavigationLink(value: AgendaRoute.waitlist) { Text("alerts.activity.offerTime") }
                .buttonStyle(.belloSecondary)
                .simultaneousGesture(TapGesture().onEnded { onSeen(item.id) })
                .accessibilityIdentifier("alerts.activity.\(item.id).followUp")
        case .noShowLimit(let clientID):
            // Start the count again lives in No-show history, with its confirmation (one owner of the reset).
            NavigationLink(value: AgendaRoute.noShowHistory(clientID: clientID)) {
                Text("noShowHistory.reset.button")
            }
            .buttonStyle(.belloSecondary)
            .simultaneousGesture(TapGesture().onEnded { onSeen(item.id) })
            .accessibilityIdentifier("alerts.activity.\(item.id).followUp")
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
        case .booked where item.atNoShowLimit:
            return LocalizedStringResource(
                "alerts.activity.bookedAtLimit", defaultValue: "\(who) booked online after reaching your no-show limit"
            )
        case .booked: return LocalizedStringResource("alerts.activity.booked", defaultValue: "\(who) booked online")
        case .cancelled:
            return LocalizedStringResource("alerts.activity.cancelled", defaultValue: "\(who) canceled")
        case .moved: return LocalizedStringResource("alerts.activity.moved", defaultValue: "\(who) rescheduled")
        case .confirmed:
            return LocalizedStringResource("alerts.activity.confirmed", defaultValue: "\(who) confirmed")
        case .late: return LocalizedStringResource("alerts.activity.late", defaultValue: "\(who) is running late")
        }
    }
}
