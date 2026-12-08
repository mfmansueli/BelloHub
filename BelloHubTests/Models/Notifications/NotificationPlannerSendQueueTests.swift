//
//  NotificationPlannerSendQueueTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The "messages to send" notices in the plan (D176): no client name, quiet hours respected, and they replace
/// "Reminders ready" once the queue plans them.
@Suite("NotificationPlanner send queue")
struct NotificationPlannerSendQueueTests {
    private let calendar = TestClock.calendar()
    private let texts = NotificationTexts.localized(in: Locale(identifier: "en"))

    private func input(_ notices: [SendQueueNotices.Notice], plans: Bool = true) -> NotificationPlanner.Input {
        var prefs = NotificationPrefs.standard
        prefs.clientRemindersEnabled = true
        let lia = Client(name: "Lia Moura", phoneE164: "+5511955550101", createdAt: TestClock.days(-100))
        let visit = makeQueueVisit(lia, at: "2026-10-02 14:00")
        var input = NotificationPlanner.Input(
            now: TestClock.now, calendar: calendar, appointments: [visit], clients: [lia], prefs: prefs
        )
        input.sendQueueNotices = notices
        input.plansSendQueue = plans
        return input
    }

    @Test("Each notice becomes one notification that names the count only")
    func notices() throws {
        let fireAt = TestClock.date("2026-10-01 18:00")
        let planned = NotificationPlanner.plan(
            input([SendQueueNotices.Notice(fireAt: fireAt, count: 3)]), texts: texts
        )
        let notice = try #require(planned.first { $0.kind == .messagesToSend })

        #expect(notice.fireDate == fireAt)
        #expect(notice.title.isEmpty)
        #expect(notice.body == "3 messages to send")
        #expect(!notice.body.contains("Lia"))
        #expect(!planned.contains { $0.kind == .remindersReady }, "the queue's notice replaces Reminders ready")
    }

    @Test("The body says only the count, in every localization", arguments: AppLocalization.allCases)
    func everyLanguage(localization: AppLocalization) throws {
        let planned = NotificationPlanner.plan(
            input([SendQueueNotices.Notice(fireAt: TestClock.date("2026-10-01 18:00"), count: 2)]),
            texts: NotificationTexts.localized(in: localization.locale)
        )
        let notice = try #require(planned.first { $0.kind == .messagesToSend })

        #expect(notice.body.contains("2"))
        #expect(!notice.body.contains("Lia") && !notice.body.contains("Moura") && !notice.body.contains("Glow"))
    }

    @Test("Without the queue, Reminders ready stays")
    func withoutQueue() {
        let planned = NotificationPlanner.plan(input([], plans: false), texts: texts)

        #expect(planned.contains { $0.kind == .remindersReady })
        #expect(!planned.contains { $0.kind == .messagesToSend })
    }

    @Test("Without the queue, Reminders ready leaves out the reminders she settled in Alerts (D216)")
    func remindersReadyReadsHerDecisions() throws {
        var open = input([], plans: false)
        let visit = try #require(open.appointments.first)
        let occurrence = MessageOccurrence.reminder(visitID: visit.id, startsAt: visit.startsAt)
        let settled: [SendQueueDecision] = [
            SendQueueDecision(dismissedAt: TestClock.now),
            SendQueueDecision(snoozedUntil: TestClock.date("2026-10-02 09:00")),
            SendQueueDecision(openedAt: TestClock.now)
        ]
        for decision in settled {
            var decided = open
            decided.decisions = [occurrence: decision]
            #expect(!NotificationPlanner.plan(decided, texts: texts).contains { $0.kind == .remindersReady })
        }
        open.decisions = [occurrence: SendQueueDecision(openedAt: TestClock.days(-1), notSentAt: TestClock.now)]
        #expect(NotificationPlanner.plan(open, texts: texts).contains { $0.kind == .remindersReady })
    }

    @Test("The notice of messages to send is not shown while she is in the app")
    func notInApp() {
        #expect(!LocalNotificationKind.messagesToSend.showsInApp)
        #expect(LocalNotificationKind.remindersReady.showsInApp)
    }
}
