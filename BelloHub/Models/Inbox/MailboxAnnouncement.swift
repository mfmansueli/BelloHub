//
//  MailboxAnnouncement.swift
//  BelloHub
//

import Foundation

/// The lock-screen words for a check-in that needs her (docs/06 section 8, owner 2026-10-11: the event only, never
/// the client's name, the service or the time). Only a reported reaction or some irritation rings; a client who feels
/// good or okay waits quietly in Alerts. Pure.
enum MailboxAnnouncement {
    struct Words: Sendable {
        let title: LocalizedStringResource
        let body: LocalizedStringResource
    }

    /// Nil when this feeling does not ring.
    static func checkIn(feeling: String) -> Words? {
        let title = LocalizedStringResource("push.mailbox.checkin.title", defaultValue: "Check-in answered")
        switch MailboxAlerts.Feeling(rawValue: feeling) {
        case .reaction?:
            return Words(title: title, body: LocalizedStringResource(
                "push.mailbox.checkin.reaction", defaultValue: "A client reports a reaction after her visit."
            ))
        case .irritated?:
            return Words(title: title, body: LocalizedStringResource(
                "push.mailbox.checkin.irritated", defaultValue: "A client reports some irritation after her visit."
            ))
        case .good?, .okay?, nil:
            return nil
        }
    }
}
