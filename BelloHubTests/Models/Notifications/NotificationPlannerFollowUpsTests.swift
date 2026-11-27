//
//  NotificationPlannerFollowUpsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// "Follow-ups due" (SET-02): the morning a client's return falls due.
@Suite("NotificationPlanner follow-ups due")
struct NotificationPlannerFollowUpsTests {
    private let calendar = TestClock.calendar()
    private let texts = NotificationTexts.localized(in: Locale(identifier: "en"))

    private func prefs(quiet: QuietHoursWindow?) -> NotificationPrefs {
        var value = NotificationPrefs.standard
        value.birthdays = false
        value.clientRemindersEnabled = false
        value.quietHours = quiet
        return value
    }

    private func reachable(name: String = "Camila Rocha") -> Client {
        Client(id: UUID(), name: name, phoneE164: "+5511955550001", createdAt: TestClock.days(-100))
    }

    private func followUps(
        history: [Appointment], clients: [Client], services: [Service], on: Bool = true,
        quiet: QuietHoursWindow? = nil, now: Date = TestClock.now, marks: [RecordMark] = [],
        plans: [SessionPlan] = []
    ) -> [PlannedNotification] {
        var value = prefs(quiet: quiet)
        value.followUpsDue = on
        return NotificationPlanner.plan(
            NotificationPlanner.Input(
                now: now, calendar: calendar, appointments: [], clients: clients, prefs: value, history: history,
                services: services, recordMarks: marks, plans: plans
            ),
            texts: texts
        ).filter { $0.kind == .followUpsDue }
    }

    @Test("A return that falls due in the coming days is announced at 10:00 that day, with the count of clients")
    func followUpsDueOnTheDay() throws {
        let service = makeService(followUpWeeks: 4)
        let ana = reachable(name: "Ana Costa")
        let bia = reachable(name: "Bia Lopes")
        // Last visits 26 days ago: four weeks after them is Saturday 3 October.
        let history = [ana, bia].map {
            makeAppointment(clientID: $0.id, daysFromNow: -26, serviceID: service.id)
        }

        let planned = followUps(history: history, clients: [ana, bia], services: [service])
        let notification = try #require(planned.first)

        #expect(planned.count == 1)
        #expect(notification.fireDate == TestClock.date("2026-10-03 10:00"))
        #expect(notification.id == "bello.followUpsDue.2026-10-03")
        #expect(notification.body == "2 clients are due to come back.")
        #expect(NotificationRoute(userInfo: notification.userInfo) == .followUps(.returns))
    }

    @Test("The Come back in she chose on the record times the alert, as in Follow-ups (JOURNEY-09)")
    func followUpsDueUsesTheRecord() throws {
        let service = makeService(followUpWeeks: 4)
        let ana = reachable(name: "Ana Costa")
        // Last visit 26 days ago (Saturday 5 September); the record says five weeks, so Saturday 10 October.
        let visit = makeAppointment(clientID: ana.id, daysFromNow: -26, serviceID: service.id)
        let mark = RecordMark(TreatmentRecord(
            clientID: ana.id, appointmentID: visit.id, serviceID: service.id, serviceName: service.name,
            createdAt: visit.startsAt, status: .finalized, returnWeeks: 5
        ))

        let planned = followUps(history: [visit], clients: [ana], services: [service], marks: [mark])

        #expect(planned.map(\.fireDate) == [TestClock.date("2026-10-10 10:00")])
    }

    @Test("Clients already overdue, with a visit booked, unreachable, or with the switch off are not announced")
    func followUpsDueSkips() {
        let service = makeService(followUpWeeks: 4)
        let overdue = reachable()
        let booked = reachable()
        let quiet = makeClient(remindersEnabled: false)
        let history = [
            makeAppointment(clientID: overdue.id, daysFromNow: -40, serviceID: service.id),
            makeAppointment(clientID: booked.id, daysFromNow: -26, serviceID: service.id),
            makeAppointment(clientID: booked.id, daysFromNow: 9, status: .booked, serviceID: service.id),
            makeAppointment(clientID: quiet.id, daysFromNow: -26, serviceID: service.id)
        ]
        let clients = [overdue, booked, quiet]

        #expect(followUps(history: history, clients: clients, services: [service]).isEmpty)
        let due = reachable()
        let dueVisit = makeAppointment(clientID: due.id, daysFromNow: -26, serviceID: service.id)
        #expect(followUps(history: [dueVisit], clients: [due], services: [service], on: false).isEmpty)
        #expect(followUps(history: [dueVisit], clients: [due], services: [], on: true).isEmpty, "no interval set")
    }

    @Test("Quiet hours hold the follow-ups notification until they end")
    func followUpsDueQuietHours() throws {
        let service = makeService(followUpWeeks: 4)
        let ana = reachable()
        let history = [makeAppointment(clientID: ana.id, daysFromNow: -26, serviceID: service.id)]
        let morning = QuietHoursWindow(fromMinutes: 22 * 60, untilMinutes: 11 * 60)

        let planned = followUps(history: history, clients: [ana], services: [service], quiet: morning)

        #expect(try #require(planned.first).fireDate == TestClock.date("2026-10-03 11:00"))
    }

    @Test("A treatment plan's next session falls due by the plan's interval, not the service's (FT-02)")
    func planSessionIsAnnounced() throws {
        let laser = makeService(name: "Laser", followUpWeeks: nil)
        let ana = reachable(name: "Ana Costa")
        let plan = SessionPlan(
            clientID: ana.id, name: "Legs", serviceID: laser.id, serviceName: laser.name, totalSessions: 6,
            intervalWeeks: 4, startDate: TestClock.days(-60), remindToRebook: true
        )
        // The last session 26 days ago: four weeks after it is Saturday 3 October.
        let visit = makeAppointment(clientID: ana.id, daysFromNow: -26, serviceID: laser.id, sessionPlanID: plan.id)

        #expect(followUps(history: [visit], clients: [ana], services: [laser]).isEmpty, "no interval without the plan")
        let planned = followUps(history: [visit], clients: [ana], services: [laser], plans: [plan])
        #expect(try #require(planned.first).fireDate == TestClock.date("2026-10-03 10:00"))
    }
}
