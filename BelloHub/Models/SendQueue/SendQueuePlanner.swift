//
//  SendQueuePlanner.swift
//  BelloHub
//

import Foundation

/// Builds the send queue (D176, canvas fila-envio-2026-12): for each client, the message her own visit or date calls
/// for, at the time it is due for her, never at night and never on a day off; then what she decided (later, don't
/// send, I didn't send it) and the chats already opened. The rules of who is due reuse their owners:
/// `RemindersReady` (who can get a reminder, the evening-before moment), `FollowUpPlanner` (returns, plans, not
/// back, birthdays) and `FreeSlotsCalculator` through `SendQueueWorkdays` (her days). Pure: `now`, her calendar
/// and every input are parameters.
enum SendQueuePlanner {
    struct Input: Sendable {
        var appointments: [Appointment]
        var clients: [Client]
        var services: [Service] = []
        var recordMarks: [RecordMark] = []
        var plans: [SessionPlan] = []
        /// Reaction notes with "Follow up" on (JOURNEY-14).
        var reactionNotes: [IncidentFollowUpMark] = []
        /// Her form links (P6): the ones sent and still not answered call for a reminder.
        var formLinks: [FormLink] = []
        /// P8: the follow-up photos she planned after her visits.
        var photoPlans: [FollowUpPhotoPlan] = []
        var messageLogs: [MessageLog] = []
        var decisions: [String: SendQueueDecision] = [:]
        /// "Don't send this to her again": `optOutKey(clientID:kind:)` pairs.
        var optOuts: Set<String> = []
        var prefs: NotificationPrefs = .standard
        var workdays: SendQueueWorkdays
        var now: Date
        var calendar: Calendar
    }

    /// How many days ahead "See all" lists.
    static let horizonDays = 7
    /// How far back a visit can still call for a message (the longest window is 3 days; a week is safe).
    static let lookBackDays = 7
    /// No message is due between 21:00 and 8:00.
    static let nightStartMinutes = 21 * 60
    static let morningMinutes = 8 * 60
    /// A visit booked less than 3 hours ahead gets no reminder.
    static let reminderLeadMinutes = 180
    /// Returns and next sessions are due 3 days before their date.
    static let returnLeadDays = 3
    /// A return still waiting after 2 weeks becomes "not back".
    static let returnBecomesNotBackDays = 14

    static func optOutKey(clientID: UUID, kind: SendQueueKind) -> String {
        "\(clientID.uuidString):\(kind.rawValue)"
    }

    static func make(_ input: Input) -> SendQueue {
        let clients = Dictionary(input.clients.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let visits = Dictionary(input.appointments.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let candidates = (visitItems(input, clients: clients) + dateItems(input, clients: clients)
            + formReminders(input, clients: clients) + followUpPhotos(input, clients: clients))
            .filter { isWanted($0, input: input) }
        let calendar = input.calendar
        let today = calendar.startOfDay(for: input.now)
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) ?? today
        let horizon = calendar.date(byAdding: .day, value: horizonDays + 1, to: today) ?? tomorrow
        var queue = SendQueue()
        for candidate in candidates {
            var item = candidate
            let decision = input.decisions[item.occurrence]
            if decision?.dismissedAt != nil { continue }
            if let opened = openedAt(item, decision: decision, input: input, visits: visits) {
                item.openedAt = opened
                if opened >= today { queue.doneToday.append(item) }
                continue
            }
            if let later = decision?.snoozedUntil, later > item.due { item.due = later }
            let isKept = decision?.keptAt.map { $0 >= today } ?? false
            if let expires = item.expires, expires <= input.now, !isKept {
                if expires >= today { queue.leftBehind.append(item) }
                continue
            }
            if item.due <= input.now {
                queue.now.append(item)
            } else if item.due < tomorrow {
                queue.laterToday.append(item)
            } else if item.due < horizon {
                queue.upcoming.append(item)
            }
        }
        return sorted(queue, calendar: calendar)
    }

    /// A reminder of a visit that is about to start (2 hours or less) and never went: the visit says "Reminder not
    /// sent" with Call beside it (canvas "Quando passa a hora"). The same window as the queue's, so the two never
    /// disagree.
    static func reminderMissed(
        _ visit: Appointment, client: Client?, prefs: NotificationPrefs, now: Date, calendar: Calendar
    ) -> Bool {
        guard prefs.clientRemindersEnabled, isRemindable(visit, client: client, requiresPhone: true),
              MessageDeliveryState.reminder(of: visit) == .readyToSend,
              case .beforeVisit(let minutes)? = SendQueueKind.reminder.window else { return false }
        let closes = visit.startsAt.addingTimeInterval(-TimeInterval(minutes * 60))
        return now >= closes && now < visit.startsAt
    }

    // MARK: - Filters

    private static func isWanted(_ item: SendQueueItem, input: Input) -> Bool {
        if input.optOuts.contains(optOutKey(clientID: item.client.id, kind: item.kind)) { return false }
        if item.kind == .reminder { return input.prefs.clientRemindersEnabled }
        return input.prefs.sendQueue.isOn(item.kind)
    }

    /// The visit can get a reminder at all (`RemindersReady`, one owner) and was booked at least 3 hours ahead.
    static func isRemindable(_ visit: Appointment, client: Client?, requiresPhone: Bool) -> Bool {
        RemindersReady.isRemindable(visit, client: client, requiresPhone: requiresPhone)
            && visit.startsAt.timeIntervalSince(visit.createdAt) >= TimeInterval(reminderLeadMinutes * 60)
    }

    // MARK: - Opened

    /// When the chat of this message was opened: by the queue, else (a reminder) the visit's own fields, else a chat
    /// of a matching kind opened anywhere since the message began to count. "I didn't send it" cancels every chat
    /// opened before it.
    private static func openedAt(
        _ item: SendQueueItem, decision: SendQueueDecision?, input: Input, visits: [UUID: Appointment]
    ) -> Date? {
        var moments: [Date] = [decision?.openedAt].compactMap { $0 }
        if item.kind == .reminder {
            switch item.appointmentID.flatMap({ visits[$0] }).map(MessageDeliveryState.reminder(of:)) {
            case .conversationOpened(let at)?, .markedSentByHer(let at)?: moments.append(at)
            default: break
            }
        } else {
            moments += input.messageLogs
                .filter { $0.clientID == item.client.id && item.kind.templates.contains($0.template) }
                .filter { $0.openedAt >= item.countsChatsSince }
                .map(\.openedAt)
        }
        guard let opened = moments.max() else { return nil }
        if let notSent = decision?.notSentAt, notSent >= opened { return nil }
        return opened
    }

    // MARK: - Order

    /// Two messages of one client on the same day become one, then each list in its order.
    private static func sorted(_ queue: SendQueue, calendar: Calendar) -> SendQueue {
        let byDue: (SendQueueItem, SendQueueItem) -> Bool = {
            ($0.due, $0.kind.priority, $0.occurrence) < ($1.due, $1.kind.priority, $1.occurrence)
        }
        var result = SendQueue()
        result.now = merged(queue.now, calendar: calendar).sorted(by: byDue)
        result.laterToday = merged(queue.laterToday, calendar: calendar).sorted(by: byDue)
        result.upcoming = merged(queue.upcoming, calendar: calendar).sorted(by: byDue)
        result.doneToday = merged(queue.doneToday, calendar: calendar).sorted {
            ($0.openedAt ?? $0.due, $0.occurrence) > ($1.openedAt ?? $1.due, $1.occurrence)
        }
        result.leftBehind = queue.leftBehind.sorted {
            ($0.expires ?? $0.due, $0.occurrence) < ($1.expires ?? $1.due, $1.occurrence)
        }
        return result
    }

    /// One item per client and day: the most urgent kind gives the words, the others ride along in `occurrences`.
    static func merged(_ items: [SendQueueItem], calendar: Calendar) -> [SendQueueItem] {
        // A form link goes alone: its row opens a send sheet, not the day's message.
        let groups = Dictionary(grouping: items) { item in
            let day = "\(item.client.id.uuidString)|\(calendar.startOfDay(for: item.due))"
            return item.kind.opensFormLink ? "\(day)|\(item.occurrence)" : day
        }
        return groups.values.map { group in
            let ordered = group.sorted { ($0.kind.priority, $0.occurrence) < ($1.kind.priority, $1.occurrence) }
            var primary = ordered[0]
            let others = ordered.dropFirst()
            primary.occurrences = [primary.occurrence] + others.map(\.occurrence)
            primary.mergedKinds = others.map(\.kind)
            primary.due = group.map(\.due).min() ?? primary.due
            if primary.openedAt != nil { primary.openedAt = group.compactMap(\.openedAt).max() }
            return primary
        }
    }
}
