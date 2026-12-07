//
//  FollowUpQueue.swift
//  BelloHub
//

import Foundation

/// The one follow-up queue (routine-a item 5): visit reminders, unfinished visits, reaction notes she wants to follow
/// up (JOURNEY-14), check-ins after a visit, returns due, clients who did not come back and birthdays, in one list
/// grouped by client. Every reason of a client stays on her row (nothing is lost by grouping); the row's main action
/// is its most urgent reason. Suggestions she snoozed, dismissed or marked as sent leave the active list and wait in
/// `setAside`. Her decisions are the send queue's (D216): a message is named the same way in both
/// (`MessageOccurrence`), so one given up in Alerts is gone here too. Booking requests are not here: they need a
/// decision about the agenda and stay in Alerts. Pure: `now`, the calendar and every input are parameters.
struct FollowUpQueue: Equatable, Sendable {
    struct Row: Identifiable, Equatable, Sendable {
        let client: Client
        /// Most urgent first.
        let items: [FollowUpItem]

        var id: UUID { client.id }
        var primary: FollowUpItem { items[0] }
        /// The earliest due date among her reasons.
        var due: Date { items.map(\.due).min() ?? primary.due }
    }

    struct Input: Sendable {
        var digest: AgendaDigest
        var appointments: [Appointment]
        var clients: [Client]
        var messageLogs: [MessageLog]
        /// The send queue's decisions, by `MessageOccurrence`.
        var decisions: [String: SendQueueDecision]
        var closings: [VisitClosing]
        var now: Date
        var calendar: Calendar
        /// Reaction notes with "Follow up" on (JOURNEY-14).
        var followUpNotes: [IncidentFollowUpMark] = []
    }

    /// The clients whose most urgent reason is of one family, under its title.
    struct Section: Identifiable, Equatable, Sendable {
        let filter: FollowUpFilter
        let rows: [Row]

        var id: FollowUpFilter { filter }
    }

    /// How far back a completed visit still suggests a check-in: today and yesterday.
    static let postVisitDays = 1

    let rows: [Row]
    let setAside: [Row]

    var isEmpty: Bool { rows.isEmpty && setAside.isEmpty }

    /// The active rows that have at least one reason of the filter, each keeping only those reasons.
    func rows(_ filter: FollowUpFilter) -> [Row] {
        Self.filtered(rows, filter)
    }

    /// The same rows in families, in the filter's own order.
    func sections(_ filter: FollowUpFilter) -> [Section] {
        let rows = rows(filter)
        return FollowUpFilter.allCases.filter { $0 != .all }.compactMap { family in
            let own = rows.filter { family.includes($0.primary.kind) }
            return own.isEmpty ? nil : Section(filter: family, rows: own)
        }
    }

    func setAside(_ filter: FollowUpFilter) -> [Row] {
        Self.filtered(setAside, filter)
    }

    /// Clients with at least one active reason of the filter.
    func count(_ filter: FollowUpFilter) -> Int {
        rows(filter).count
    }

    static func make(_ input: Input) -> FollowUpQueue {
        let byID = Dictionary(input.clients.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let away = notBack(input)
        // Not back replaces Return due for the same client (JOURNEY-09): one reason, one message, not two lines that
        // both say "come back soon" and stay "Ready to send" after the win-back went.
        let awayIDs = Set(away.map(\.clientID))
        let items = reminders(input) + unfinished(input) + reactions(input, clients: byID)
            + postVisits(input, clients: byID)
            + returns(input).filter { !awayIDs.contains($0.clientID) } + away + birthdays(input)
        let delivered = items.map { withDelivery($0, input: input) }
        var active: [FollowUpItem] = []
        var aside: [FollowUpItem] = []
        for item in delivered {
            let decision = input.decisions[item.occurrence]
            if item.kind != .unfinishedVisit, decision?.setsAside(at: input.now) == true {
                aside.append(item)
            } else if item.kind == .reminder, item.delivery.isMarkedSent {
                aside.append(item)
            } else {
                active.append(item)
            }
        }
        return FollowUpQueue(rows: grouped(active, clients: byID), setAside: grouped(aside, clients: byID))
    }

    // MARK: - Reasons

    private static func reminders(_ input: Input) -> [FollowUpItem] {
        input.digest.remindersReady.map { ready in
            var item = FollowUpItem(
                kind: .reminder, clientID: ready.client.id, occurrence: MessageOccurrence.reminder(
                    visitID: ready.appointment.id, startsAt: ready.appointment.startsAt
                ),
                due: ready.appointment.startsAt,
                reason: .reminder(visitStart: ready.appointment.startsAt, serviceName: ready.appointment.serviceName)
            )
            item.appointmentID = ready.appointment.id
            item.serviceName = ready.appointment.serviceName
            return item
        }
    }

    private static func unfinished(_ input: Input) -> [FollowUpItem] {
        input.closings.filter { $0.isDeferred && !$0.isComplete }.map { closing in
            var item = FollowUpItem(
                kind: .unfinishedVisit, clientID: closing.clientID, occurrence: "visit:\(closing.id)",
                due: closing.recordCreatedAt,
                reason: .unfinishedVisit(serviceName: closing.serviceName, openSteps: closing.openSteps)
            )
            item.recordID = closing.id
            item.appointmentID = closing.appointmentID
            item.serviceName = closing.serviceName
            return item
        }
    }

    /// Each note that still asks for a follow-up, until she turns it off in the note; an archived client is left out.
    private static func reactions(_ input: Input, clients: [UUID: Client]) -> [FollowUpItem] {
        input.followUpNotes.filter(\.needsFollowUp).compactMap { note -> FollowUpItem? in
            guard let client = clients[note.clientID], !client.isArchived else { return nil }
            var item = FollowUpItem(
                kind: .reactionFollowUp, clientID: client.id, occurrence: MessageOccurrence.reaction(noteID: note.id),
                due: note.occurredAt,
                reason: .reactionFollowUp(occurredAt: note.occurredAt)
            )
            item.incidentID = note.id
            return item
        }
    }

    /// Completed visits of today and yesterday whose client can be reached.
    private static func postVisits(_ input: Input, clients: [UUID: Client]) -> [FollowUpItem] {
        let today = input.calendar.startOfDay(for: input.now)
        guard let start = input.calendar.date(byAdding: .day, value: -postVisitDays, to: today) else { return [] }
        return input.appointments
            .filter { $0.status == .completed && $0.startsAt >= start && $0.startsAt <= input.now }
            .compactMap { visit -> FollowUpItem? in
                guard let client = clients[visit.clientID], !client.isArchived, client.remindersEnabled,
                      client.phoneE164?.isEmpty == false else { return nil }
                var item = FollowUpItem(
                    kind: .postVisit, clientID: client.id, occurrence: MessageOccurrence.checkIn(visitID: visit.id),
                    due: visit.startsAt,
                    reason: .postVisit(visitStart: visit.startsAt, serviceName: visit.serviceName)
                )
                item.appointmentID = visit.id
                item.serviceName = visit.serviceName
                return item
            }
    }

    private static func returns(_ input: Input) -> [FollowUpItem] {
        input.digest.followUps.map { followUp in
            if let plan = followUp.plan { return planSession(plan, followUp: followUp) }
            var item = FollowUpItem(
                kind: .returnDue, clientID: followUp.clientID,
                occurrence: MessageOccurrence.returnDue(clientID: followUp.clientID, lastVisit: followUp.lastVisit),
                due: followUp.dueSince,
                reason: .returnDue(
                    serviceName: followUp.serviceName, intervalWeeks: followUp.intervalWeeks,
                    lastVisit: followUp.lastVisit
                )
            )
            item.serviceName = followUp.serviceName
            item.serviceID = followUp.serviceID
            return item
        }
    }

    /// A plan's session due: one occurrence per session, so setting aside session 3 never hides session 4.
    private static func planSession(_ plan: FollowUp.PlanSession, followUp: FollowUp) -> FollowUpItem {
        var item = FollowUpItem(
            kind: .returnDue, clientID: followUp.clientID,
            occurrence: MessageOccurrence.planSession(planID: plan.planID, session: plan.session),
            due: followUp.dueSince,
            reason: .planSessionDue(planName: plan.planName, session: plan.session, totalSessions: plan.totalSessions)
        )
        item.serviceName = followUp.serviceName
        item.serviceID = plan.serviceID
        item.sessionPlanID = plan.planID
        item.suggestedDay = followUp.dueSince
        return item
    }

    private static func notBack(_ input: Input) -> [FollowUpItem] {
        input.digest.winBack.map { candidate in
            let lastDay = input.calendar.startOfDay(for: candidate.lastVisit)
            let due = input.calendar.date(byAdding: .day, value: candidate.thresholdDays, to: lastDay)
                ?? candidate.lastVisit
            var item = FollowUpItem(
                kind: .notBack, clientID: candidate.clientID,
                occurrence: MessageOccurrence.notBack(clientID: candidate.clientID, lastVisit: candidate.lastVisit),
                due: due, reason: .notBack(daysSinceLastVisit: candidate.daysSinceLastVisit)
            )
            item.serviceID = candidate.serviceID
            return item
        }
    }

    private static func birthdays(_ input: Input) -> [FollowUpItem] {
        input.digest.birthdays.map { birthday in
            let year = input.calendar.component(.year, from: birthday.date)
            return FollowUpItem(
                kind: .birthday, clientID: birthday.clientID,
                occurrence: MessageOccurrence.birthday(clientID: birthday.clientID, year: year),
                due: birthday.date, reason: .birthday(date: birthday.date, isToday: birthday.isToday)
            )
        }
    }

    // MARK: - Messages

    /// Where the item's message stands: the visit's own reminder fields for a reminder; otherwise her mark, then the
    /// newest chat of the matching kind opened for the client since the item became due (a week earlier for a
    /// birthday, which is listed ahead).
    private static func withDelivery(_ item: FollowUpItem, input: Input) -> FollowUpItem {
        var updated = item
        if item.kind == .reminder {
            let visit = input.appointments.first { $0.id == item.appointmentID }
            updated.delivery = visit.map(MessageDeliveryState.reminder(of:)) ?? .readyToSend
            return updated
        }
        let since = item.kind == .birthday
            ? input.calendar.date(byAdding: .day, value: -7, to: item.due) ?? item.due
            : item.due
        let opened = input.messageLogs
            .filter { $0.clientID == item.clientID && item.kind.messageTemplates.contains($0.template) }
            .filter { $0.openedAt >= since }
            .map(\.openedAt).max()
        updated.delivery = MessageDeliveryState.make(
            openedAt: opened, markedSentAt: input.decisions[item.occurrence]?.openedAt
        )
        return updated
    }

    // MARK: - Grouping

    /// One row per client, her reasons most urgent first; rows by their main reason's urgency, then by the earliest
    /// due date. A client who no longer exists (merged, deleted) is left out rather than shown without a name.
    private static func grouped(_ items: [FollowUpItem], clients: [UUID: Client]) -> [Row] {
        let byClient = Dictionary(grouping: items, by: \.clientID)
        let rows = byClient.compactMap { clientID, items -> Row? in
            guard let client = clients[clientID] else { return nil }
            let sorted = items.sorted {
                ($0.kind.priority, $0.due, $0.occurrence) < ($1.kind.priority, $1.due, $1.occurrence)
            }
            return Row(client: client, items: sorted)
        }
        return rows.sorted {
            ($0.primary.kind.priority, $0.due, $0.client.id.uuidString)
                < ($1.primary.kind.priority, $1.due, $1.client.id.uuidString)
        }
    }

    private static func filtered(_ rows: [Row], _ filter: FollowUpFilter) -> [Row] {
        guard filter != .all else { return rows }
        return rows.compactMap { row in
            let kept = row.items.filter { filter.includes($0.kind) }
            return kept.isEmpty ? nil : Row(client: row.client, items: kept)
        }
    }
}
