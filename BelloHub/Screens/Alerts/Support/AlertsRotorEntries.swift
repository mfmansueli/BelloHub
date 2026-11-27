//
//  AlertsRotorEntries.swift
//  BelloHub
//

import Foundation

/// The stops of the "Needs your answer" rotor on Alerts (accessibility-excellence.md section 3, item 1): the cards
/// that wait for her decision, in the order the screen shows them: a move the booking page refused, an online booking
/// over a visit she added, booking and reschedule requests, "Is this {client}?", and the copy, deletion and unmatched
/// items from the mailbox. News she only reads (activity, check-ins, records to write) is not in it. Each stop is the
/// card's own identifier (`AlertCard`), and says what it is and who: "Booking request, Ana Costa". Pure.
enum AlertsRotorEntries {
    struct Input {
        var attention: BookingAttentionAlerts = .empty
        var inbox: InboxAlerts = .empty
        var identities: [UnprovenBookings.Question] = []
        var mailbox: MailboxAlerts = .empty
    }

    static func needsAnswer(_ input: Input, locale: Locale) -> [RotorEntry] {
        func entry(_ id: String, _ title: LocalizedStringResource, _ who: String?) -> RotorEntry {
            RotorEntry(id: id, label: SpokenLabel.join([title.resolved(in: locale), who], locale: locale))
        }
        var entries = input.attention.refusedMoves.map {
            let title = LocalizedStringResource("alerts.moveRefused.title")
            return entry("alerts.moveRefused.\($0.id.uuidString)", title, $0.clientName)
        }
        entries += input.attention.overlaps.map {
            entry("alerts.overlap.\($0.id)", LocalizedStringResource("alerts.overlap.title"), $0.clientName)
        }
        entries += input.inbox.bookingRequests.map {
            entry("alerts.request.\($0.id)", LocalizedStringResource("alerts.request.title"), $0.client.name)
        }
        entries += input.inbox.reschedules.map {
            entry("alerts.reschedule.\($0.id)", LocalizedStringResource("alerts.reschedule.title"), $0.clientName)
        }
        entries += input.identities.map { question in
            let client = question.clientName
            return entry(
                "alerts.identity.\(question.id)",
                LocalizedStringResource("alerts.identity.title", defaultValue: "Is this \(client)?"), nil
            )
        }
        entries += input.mailbox.items.compactMap { mailboxEntry($0, locale: locale) }
        return entries
    }

    private static func mailboxEntry(_ item: MailboxAlerts.Item, locale: Locale) -> RotorEntry? {
        let title: LocalizedStringResource
        let who: String?
        switch item {
        case let .dataRequest(_, isDeletion, name, _, _, matched, _, _):
            title = isDeletion
                ? LocalizedStringResource("alerts.mailbox.delete.title")
                : LocalizedStringResource("alerts.mailbox.copy.title")
            who = matched?.name ?? name
        case .unmatched:
            title = LocalizedStringResource("alerts.mailbox.unmatched.title")
            who = nil
        case .checkin, .unopened:
            return nil
        }
        return RotorEntry(
            id: "alerts.mailbox.\(item.id)",
            label: SpokenLabel.join([title.resolved(in: locale), who], locale: locale)
        )
    }
}
