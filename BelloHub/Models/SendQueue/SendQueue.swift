//
//  SendQueue.swift
//  BelloHub
//

import Foundation

/// The send queue at one moment (D176): what to send now, what comes later today and on the next days, what she
/// already sent today, and what passed its time today unsent. Built by `SendQueuePlanner`. Pure.
struct SendQueue: Equatable, Sendable {
    /// Due and still sendable, soonest first.
    var now: [SendQueueItem] = []
    /// Due later today, by time.
    var laterToday: [SendQueueItem] = []
    /// Due on the coming days, by time.
    var upcoming: [SendQueueItem] = []
    /// Chats opened today, newest first. "I didn't send it" puts one back.
    var doneToday: [SendQueueItem] = []
    /// Passed their time today without a chat: only "See all" lists them, never Alerts (no guilt list).
    var leftBehind: [SendQueueItem] = []

    static let empty = SendQueue()

    /// What "Send one by one" walks: the messages due now that have a number. A form link (follow-up photos) is sent
    /// from its own sheet.
    var oneByOne: [SendQueueItem] { now.filter { $0.hasPhone && !$0.kind.opensFormLink } }

    /// The next message that is not due yet, for "Next: 17:30".
    var next: SendQueueItem? {
        (laterToday + upcoming).min { $0.due < $1.due }
    }

    /// Nothing to show at all, now or later.
    var isEmpty: Bool {
        now.isEmpty && laterToday.isEmpty && upcoming.isEmpty && doneToday.isEmpty && leftBehind.isEmpty
    }

    /// Every item the screens can act on, to find one by its id.
    var all: [SendQueueItem] { now + laterToday + upcoming + doneToday + leftBehind }

    func item(_ id: String) -> SendQueueItem? {
        all.first { $0.id == id }
    }
}
