//
//  SendQueueItem.swift
//  BelloHub
//

import Foundation

/// One message of the send queue: to whom, why (`kind`), when it is due for that client, until when it can still
/// go, and what its words need (the visit's day and service, a plan's name). Two messages of one client on the same
/// day are one item: `occurrences` names them all, so sending it settles both.
struct SendQueueItem: Identifiable, Equatable, Sendable {
    let kind: SendQueueKind
    let client: Client
    /// Names this message (`reminder:<visit>:<start>`, `birthday:<client>:<year>`): decisions are kept by it.
    let occurrence: String
    /// When it is due for this client: never at night, never on a day off.
    var due: Date
    /// When it stops being sendable; nil never passes.
    var expires: Date?
    var appointmentID: UUID?
    var visitStart: Date?
    var visitEnd: Date?
    var serviceName: String?
    /// The treatment plan of a next-session message.
    var planName: String?
    /// The birthday it wishes, so a late one can say so.
    var birthdayDate: Date?
    /// P6: the form link a "Reminder to answer" is about (its title, when it was sent, whether it was opened).
    var formLink: FormLink?
    /// P8: the form whose link a "Follow-up photos" row sends.
    var photoFormID: UUID?
    /// Chats opened before this moment do not count as this message (the visit's start, a week before a birthday).
    var countsChatsSince: Date
    /// Every occurrence this item stands for, its own first.
    var occurrences: [String]
    /// The other kinds merged into it, most urgent first.
    var mergedKinds: [SendQueueKind] = []
    /// When the chat was opened (by the queue or anywhere else); nil while it waits.
    var openedAt: Date?

    var id: String { occurrence }

    /// A number WhatsApp or Messages can open. Without one the row asks for it and "one by one" skips it.
    var hasPhone: Bool { MessageLinks.digits(ofE164: client.phoneE164) != nil }

    init(
        kind: SendQueueKind, client: Client, occurrence: String, due: Date, expires: Date? = nil,
        countsChatsSince: Date? = nil
    ) {
        self.kind = kind
        self.client = client
        self.occurrence = occurrence
        self.due = due
        self.expires = expires
        self.countsChatsSince = countsChatsSince ?? due
        occurrences = [occurrence]
    }

    /// Past its due day and still waiting: the row says "late" (a reminder's text already says "today").
    func isLate(now: Date, calendar: Calendar) -> Bool {
        kind.window != nil && calendar.startOfDay(for: due) < calendar.startOfDay(for: now)
    }

    /// Whole days it has waited, for the kinds that never pass ("Waiting for 5 days"); 0 on its first day.
    func waitingDays(now: Date, calendar: Calendar) -> Int {
        guard kind.window == nil else { return 0 }
        let from = calendar.startOfDay(for: due)
        let today = calendar.startOfDay(for: now)
        return max(0, calendar.dateComponents([.day], from: from, to: today).day ?? 0)
    }

    /// A birthday wished after its day: the text becomes a belated one.
    func isBelated(now: Date, calendar: Calendar) -> Bool {
        guard kind == .birthday, let birthdayDate else { return false }
        return calendar.startOfDay(for: birthdayDate) < calendar.startOfDay(for: now)
    }
}
