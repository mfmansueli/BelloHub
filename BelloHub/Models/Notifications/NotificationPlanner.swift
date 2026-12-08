//
//  NotificationPlanner.swift
//  BelloHub
//

import Foundation

/// Decides which local notifications the iPhone schedules: the next-visit reminder to the professional, birthdays (the
/// day before), the daily summary, "reminders ready" (the evening before, D31), "records to complete" and "follow-ups
/// due" (the morning a client's return falls due). Pure: `now` and the calendar (the
/// business time zone) come in, and the texts come from `NotificationTexts`, which cannot carry a name.
///
/// Quiet hours hold a notification until the window ends, or drop it when that would be too late to matter. The urgent
/// exceptions (a client running late, a cancellation of a visit today) are server events (S8) and go through
/// `deliveryDate` the same way.
enum NotificationPlanner {
    struct Input: Sendable {
        var now: Date
        var calendar: Calendar
        var appointments: [Appointment]
        var clients: [Client]
        var prefs: NotificationPrefs
        /// Visits waiting for their record right now (`RecordPending`): only the count reaches the planner.
        var recordsToWrite = 0
        /// Her visits of today and tomorrow, any status and any hour (JOURNEY-04): the evening nudge counts the day's
        /// visits still open (`DayCloseNudge`).
        var dayVisits: [Appointment] = []
        /// The check-ins she asked to be reminded of (client ids and times only).
        var checkIns: [CheckInReminder] = []
        /// Every visit she has (past ones included) and her services, for "follow-ups due": the rule needs each
        /// client's last completed visit and its service's interval. Empty when the switch is off.
        var history: [Appointment] = []
        var services: [Service] = []
        /// The records' clear marks (JOURNEY-09): a walk-in she recorded counts as a last visit, and "Come back in N
        /// weeks" times the return, as in Follow-ups, so the alert rings on the day the Returns list has her.
        var recordMarks: [RecordMark] = []
        /// Her treatment plans (FT-02): a plan's next session falls due by the plan's own interval, as in Returns.
        var plans: [SessionPlan] = []
        /// D176: when the send queue has messages due (`SendQueueNotices`), counts only.
        var sendQueueNotices: [SendQueueNotices.Notice] = []
        /// The send queue was worked out for this plan: its notice then replaces "Reminders ready", which only
        /// counted the reminders the queue already holds.
        var plansSendQueue = false
        /// D188 H2.6: patch tests saved with "See later", each reminded when its watch time ends.
        var waitingPatchTests: [PatchTest] = []
        /// D216: what she decided about each message in Alerts (`SendQueueService.decisions`, keyed by
        /// `MessageOccurrence`). "Reminders ready" leaves out the reminders she gave up, put off past the alert or
        /// sent from Alerts, so it never counts more than Alerts holds.
        var decisions: [String: SendQueueDecision] = [:]
    }

    /// Minutes before a visit that the professional is told.
    static let nextVisitLeadMinutes = 15
    /// Birthday notifications arrive at this time of the day before (minutes from midnight).
    static let birthdayMinutes = 9 * 60
    /// The daily summary arrives at this time (minutes from midnight).
    static let dailySummaryMinutes = 8 * 60
    /// "Follow-ups due" arrives at this time on the day a client's return falls due (minutes from midnight).
    static let followUpsDueMinutes = 10 * 60
    /// How many days ahead the planner looks. The phone keeps only 64 pending notifications, so the plan is rebuilt
    /// after every calendar change and every time the app opens.
    static let horizonDays = 14
    /// Headroom under the system's limit of 64 pending notifications.
    static let maximumCount = 60

    static func plan(_ input: Input, texts: NotificationTexts) -> [PlannedNotification] {
        var planned: [PlannedNotification] = []
        planned += nextVisits(input, texts: texts)
        if input.prefs.birthdays { planned += birthdays(input, texts: texts) }
        if input.prefs.dailySummary { planned += dailySummaries(input, texts: texts) }
        let sendsQueueNotices = input.plansSendQueue && input.prefs.sendQueue.notifies
        if input.prefs.clientRemindersEnabled, !sendsQueueNotices { planned += remindersReady(input, texts: texts) }
        if sendsQueueNotices { planned += messagesToSend(input, texts: texts) }
        if input.prefs.recordsToWrite { planned += recordsToWrite(input, texts: texts) }
        // She asked for each one herself, so no switch turns them off.
        planned += checkIns(input, texts: texts)
        planned += patchTestChecks(input, texts: texts)
        if input.prefs.followUpsDue { planned += followUpsDue(input, texts: texts) }
        return Array(planned.sorted { ($0.fireDate, $0.id) < ($1.fireDate, $1.id) }.prefix(maximumCount))
    }

    /// When a notification of `kind` that wanted to arrive at `fireAt` is delivered: at once when it is urgent or the
    /// phone is not in quiet hours, otherwise when the quiet window ends. Nil when there is no release moment, so the
    /// caller drops it.
    static func deliveryDate(
        kind: AlertKind, fireAt: Date, visitStartsAt: Date?, window: QuietHoursWindow?, calendar: Calendar
    ) -> Date? {
        if QuietHours.shouldDeliverNow(
            kind: kind, visitStartsAt: visitStartsAt, at: fireAt, window: window, calendar: calendar
        ) { return fireAt }
        return QuietHours.nextRelease(after: fireAt, window: window, calendar: calendar)
    }

    // MARK: - Kinds

    private static func nextVisits(_ input: Input, texts: NotificationTexts) -> [PlannedNotification] {
        upcoming(input).compactMap { visit in
            let fire = visit.startsAt.addingTimeInterval(-TimeInterval(nextVisitLeadMinutes * 60))
            guard fire > input.now,
                  let delivery = deliveryDate(
                    kind: .nextVisit, fireAt: fire, visitStartsAt: visit.startsAt, window: input.prefs.quietHours,
                    calendar: input.calendar
                  ),
                  delivery < visit.startsAt else { return nil }
            return PlannedNotification(
                id: "\(PlannedNotification.identifierPrefix)nextVisit.\(visit.id.uuidString)", kind: .nextVisit,
                fireDate: delivery, title: texts.nextVisitTitle, body: texts.nextVisitBody,
                targetID: visit.id.uuidString, bookingID: visit.bookingID
            )
        }
    }

    private static func birthdays(_ input: Input, texts: NotificationTexts) -> [PlannedNotification] {
        let upcoming = FollowUpPlanner.birthdays(
            clients: input.clients, now: input.now, calendar: input.calendar, daysAhead: horizonDays
        )
        let days = Set(upcoming.map(\.date))
        return days.compactMap { day -> PlannedNotification? in
            guard let eve = input.calendar.date(byAdding: .day, value: -1, to: day),
                  let fire = time(birthdayMinutes, on: eve, calendar: input.calendar), fire > input.now,
                  let delivery = deliveryDate(
                    kind: .birthday, fireAt: fire, visitStartsAt: nil, window: input.prefs.quietHours,
                    calendar: input.calendar
                  ) else { return nil }
            return PlannedNotification(
                id: "\(PlannedNotification.identifierPrefix)birthday.\(key(of: day, calendar: input.calendar))",
                kind: .birthday, fireDate: delivery, title: texts.birthdayTitle, body: texts.birthdayBody
            )
        }
    }

    private static func dailySummaries(_ input: Input, texts: NotificationTexts) -> [PlannedNotification] {
        let visits = upcoming(input)
        let today = input.calendar.startOfDay(for: input.now)
        return (0..<horizonDays).compactMap { offset -> PlannedNotification? in
            guard let day = input.calendar.date(byAdding: .day, value: offset, to: today),
                  let fire = time(dailySummaryMinutes, on: day, calendar: input.calendar), fire > input.now,
                  let delivery = deliveryDate(
                    kind: .dailySummary, fireAt: fire, visitStartsAt: nil, window: input.prefs.quietHours,
                    calendar: input.calendar
                  ) else { return nil }
            let count = visits.filter { input.calendar.isDate($0.startsAt, inSameDayAs: day) }.count
            guard count > 0 else { return nil }
            return PlannedNotification(
                id: "\(PlannedNotification.identifierPrefix)dailySummary.\(key(of: day, calendar: input.calendar))",
                kind: .dailySummary, fireDate: delivery, title: texts.dailySummaryTitle,
                body: texts.dailySummaryBody(count)
            )
        }
    }

    private static func remindersReady(_ input: Input, texts: NotificationTexts) -> [PlannedNotification] {
        let byID = Dictionary(input.clients.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let remindable = upcoming(input).filter {
            $0.reminderSentAt == nil && $0.reminderMarkedSentAt == nil
                && RemindersReady.isRemindable($0, client: byID[$0.clientID])
        }
        let byDay = Dictionary(grouping: remindable) { input.calendar.startOfDay(for: $0.startsAt) }
        return byDay.compactMap { day, dayVisits -> PlannedNotification? in
            guard let first = dayVisits.first,
                  let moment = RemindersReady.moment(
                    forVisitAt: first.startsAt, prefs: input.prefs, calendar: input.calendar
                  ), moment > input.now else { return nil }
            let visits = dayVisits.filter { !isSettled($0, at: moment, decisions: input.decisions) }
            guard !visits.isEmpty,
                  let delivery = deliveryDate(
                    kind: .remindersReady, fireAt: moment, visitStartsAt: nil, window: input.prefs.quietHours,
                    calendar: input.calendar
                  ) else { return nil }
            return PlannedNotification(
                id: "\(PlannedNotification.identifierPrefix)remindersReady.\(key(of: day, calendar: input.calendar))",
                kind: .remindersReady, fireDate: delivery, title: texts.remindersReadyTitle,
                body: texts.remindersReadyBody(visits.count)
            )
        }
    }

    /// A reminder she settled in Alerts (D216): given up, put off past `moment`, or its chat opened since her last
    /// "I didn't send it".
    private static func isSettled(
        _ visit: Appointment, at moment: Date, decisions: [String: SendQueueDecision]
    ) -> Bool {
        guard let decision = decisions[MessageOccurrence.reminder(visitID: visit.id, startsAt: visit.startsAt)]
        else { return false }
        if decision.setsAside(at: moment) { return true }
        guard let opened = decision.openedAt else { return false }
        return decision.notSentAt.map { $0 < opened } ?? true
    }

    /// D176: at most 2 a day, on her working days (`SendQueueNotices`); quiet hours hold them like any other.
    private static func messagesToSend(_ input: Input, texts: NotificationTexts) -> [PlannedNotification] {
        input.sendQueueNotices.compactMap { notice -> PlannedNotification? in
            guard notice.fireAt > input.now, notice.count >= 1,
                  let delivery = deliveryDate(
                    kind: LocalNotificationKind.messagesToSend.alertKind, fireAt: notice.fireAt, visitStartsAt: nil,
                    window: input.prefs.quietHours, calendar: input.calendar
                  ) else { return nil }
            let stamp = Int(notice.fireAt.timeIntervalSince1970)
            return PlannedNotification(
                id: "\(PlannedNotification.identifierPrefix)messagesToSend.\(stamp)", kind: .messagesToSend,
                fireDate: delivery, title: "", body: texts.messagesToSendBody(notice.count)
            )
        }
    }

    /// One nudge, this evening (or tomorrow evening when it has passed), while the day has visits to close or records
    /// are owed (JOURNEY-04, `DayCloseNudge`): after her last visit, never before 19:00. The plan is rebuilt after
    /// every change in the vault, so a visit closed or a record written meanwhile takes it away.
    private static func recordsToWrite(_ input: Input, texts: NotificationTexts) -> [PlannedNotification] {
        guard let nudge = DayCloseNudge.plan(
            visits: input.dayVisits, recordsOwed: input.recordsToWrite, now: input.now, calendar: input.calendar
        ), let delivery = deliveryDate(
            kind: LocalNotificationKind.recordsToWrite.alertKind, fireAt: nudge.fireAt, visitStartsAt: nil,
            window: input.prefs.quietHours, calendar: input.calendar
        ) else { return [] }
        let toClose = nudge.visitsToClose > 0
        return [PlannedNotification(
            id: "\(PlannedNotification.identifierPrefix)recordsToWrite", kind: .recordsToWrite, fireDate: delivery,
            title: toClose ? texts.closeDayTitle : texts.recordsToWriteTitle,
            body: toClose ? texts.closeDayBody(nudge.total) : texts.recordsToWriteBody(nudge.total)
        )]
    }

    /// Each reminder she asked for, at its time (or when quiet hours end); a tap opens the note it was set for, else
    /// the client's record.
    private static func checkIns(_ input: Input, texts: NotificationTexts) -> [PlannedNotification] {
        input.checkIns.compactMap { reminder in
            guard reminder.fireAt > input.now,
                  let delivery = deliveryDate(
                    kind: LocalNotificationKind.checkInReminder.alertKind, fireAt: reminder.fireAt, visitStartsAt: nil,
                    window: input.prefs.quietHours, calendar: input.calendar
                  ) else { return nil }
            return PlannedNotification(
                id: "\(PlannedNotification.identifierPrefix)checkIn.\(reminder.clientID.uuidString)",
                kind: .checkInReminder, fireDate: delivery, title: texts.checkInTitle, body: texts.checkInBody,
                targetID: reminder.clientID.uuidString, noteID: reminder.incidentID?.uuidString
            )
        }
    }

    /// D188 H2.6: each patch test saved with "See later", when its watch time ends; a tap opens the client's record.
    private static func patchTestChecks(_ input: Input, texts: NotificationTexts) -> [PlannedNotification] {
        input.waitingPatchTests.compactMap { test in
            guard test.isWaiting, test.checkAt > input.now,
                  let delivery = deliveryDate(
                    kind: LocalNotificationKind.patchTestCheck.alertKind, fireAt: test.checkAt, visitStartsAt: nil,
                    window: input.prefs.quietHours, calendar: input.calendar
                  ) else { return nil }
            return PlannedNotification(
                id: "\(PlannedNotification.identifierPrefix)patchTest.\(test.id.uuidString)",
                kind: .patchTestCheck, fireDate: delivery, title: texts.patchTestTitle, body: texts.patchTestBody,
                targetID: test.clientID.uuidString, noteID: nil
            )
        }
    }

    /// One notification on each coming day on which at least one client's return falls due (her service's follow-up
    /// interval after her last completed visit, with nothing booked: `FollowUpPlanner.dueFollowUps`). Clients already
    /// overdue are not announced again: they wait in Follow-ups, so the phone does not repeat itself every morning.
    private static func followUpsDue(_ input: Input, texts: NotificationTexts) -> [PlannedNotification] {
        let today = input.calendar.startOfDay(for: input.now)
        guard let horizon = input.calendar.date(byAdding: .day, value: horizonDays, to: today) else { return [] }
        let booked = Set(input.history.filter { $0.status.holdsTime && $0.startsAt >= input.now }.map(\.clientID))
        // Evaluated at the end of the horizon so returns that fall due in the coming days are known now; a client
        // with a visit booked from today on is left out (the rule itself would only look past the horizon).
        let due = FollowUpPlanner.dueFollowUps(
            clients: input.clients, appointments: input.history, services: input.services, marks: input.recordMarks,
            plans: input.plans, now: horizon, calendar: input.calendar
        )
        .filter { !booked.contains($0.clientID) && $0.dueSince >= today && $0.dueSince < horizon }
        let byDay = Dictionary(grouping: due) { input.calendar.startOfDay(for: $0.dueSince) }
        return byDay.compactMap { day, followUps -> PlannedNotification? in
            guard let fire = time(followUpsDueMinutes, on: day, calendar: input.calendar), fire > input.now,
                  let delivery = deliveryDate(
                    kind: .followUpsDue, fireAt: fire, visitStartsAt: nil, window: input.prefs.quietHours,
                    calendar: input.calendar
                  ) else { return nil }
            return PlannedNotification(
                id: "\(PlannedNotification.identifierPrefix)followUpsDue.\(key(of: day, calendar: input.calendar))",
                kind: .followUpsDue, fireDate: delivery, title: texts.followUpsDueTitle,
                body: texts.followUpsDueBody(Set(followUps.map(\.clientID)).count)
            )
        }
    }

    // MARK: - Helpers

    private static func upcoming(_ input: Input) -> [Appointment] {
        let end = input.calendar.date(byAdding: .day, value: horizonDays, to: input.now)
            ?? input.now.addingTimeInterval(TimeInterval(horizonDays * 86_400))
        return input.appointments
            .filter { $0.status.holdsTime && $0.startsAt > input.now && $0.startsAt < end }
            .sorted { $0.startsAt < $1.startsAt }
    }

    private static func time(_ minutes: Int, on day: Date, calendar: Calendar) -> Date? {
        calendar.date(
            bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: day, matchingPolicy: .nextTime
        )
    }

    /// `2026-10-01`, the day in the business time zone: part of an identifier, so a day has one notification per kind.
    private static func key(of day: Date, calendar: Calendar) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: day)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }
}
