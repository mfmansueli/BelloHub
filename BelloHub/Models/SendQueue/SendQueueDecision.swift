//
//  SendQueueDecision.swift
//  BelloHub
//

import Foundation

/// What she did with one message of the send queue, kept on this iPhone (`SendQueueService`, per user: ids, dates
/// and a channel only). Keyed by the message's occurrence, so a new visit is a new message.
struct SendQueueDecision: Equatable, Codable, Sendable {
    /// "Later": it waits until then.
    var snoozedUntil: Date?
    /// "Don't send": it leaves the queue.
    var dismissedAt: Date?
    /// She opened the chat from the queue.
    var openedAt: Date?
    /// "I didn't send it": every chat opened before this moment no longer counts, so it is back in the queue.
    var notSentAt: Date?
    /// "Send anyway" on a message that was left behind: it stays sendable today.
    var keptAt: Date?

    /// Whether the suggestion is out of the follow-up list at `now`: given up, or put off until later.
    func setsAside(at now: Date) -> Bool {
        if dismissedAt != nil { return true }
        if let snoozedUntil { return snoozedUntil > now }
        return false
    }
}
