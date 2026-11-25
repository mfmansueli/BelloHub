//
//  AlertsFocus.swift
//  BelloHub
//

import Foundation

/// A place inside the Alerts tab that a tapped notification opens (T1): the tab scrolls to it, and waits for it when
/// it is not on screen yet (a check-in is opened again from the sealed mailbox after a cold start or an unlock).
enum AlertsFocus: Hashable, Sendable {
    /// One card of "From your clients", by its mailbox item id.
    case mailboxItem(id: String)
    /// "Visits to close" and "Records to complete", where the records she owes are listed.
    case recordsOwed

    /// Whether the place is on the list now: a card she can see, or at least one visit to close or record owed.
    func isShown(in mailbox: MailboxAlerts, recordsOwed: Bool) -> Bool {
        switch self {
        case .mailboxItem(let id): mailbox.items.contains { $0.id == id } || mailbox.imported.contains { $0.id == id }
        case .recordsOwed: recordsOwed
        }
    }

    /// The scroll anchor of the place.
    var anchor: String {
        switch self {
        case .mailboxItem(let id): "alerts.anchor.mailbox.\(id)"
        case .recordsOwed: "alerts.anchor.recordsOwed"
        }
    }
}
