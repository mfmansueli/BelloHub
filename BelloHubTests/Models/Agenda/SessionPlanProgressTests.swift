//
//  SessionPlanProgressTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("SessionPlanProgress")
struct SessionPlanProgressTests {
    private let calendar = TestClock.calendar()
    private let clientID = UUID()

    /// The prototype's plan: "Skin barrier repair", 6 sessions every 4 weeks, today is session 3.
    private func plan() -> SessionPlan {
        SessionPlan(id: UUID(), clientID: clientID, name: "Skin barrier repair", totalSessions: 6, intervalWeeks: 4,
                    startDate: TestClock.days(-56), remindToRebook: true)
    }

    private func done(_ plan: SessionPlan, daysAgo: [Int]) -> [Appointment] {
        daysAgo.map { makeAppointment(clientID: clientID, daysFromNow: -$0, sessionPlanID: plan.id) }
    }

    @Test("Two sessions done means session 3 of 6 is current")
    func sessionThreeOfSix() {
        let plan = plan()
        let visits = done(plan, daysAgo: [56, 28])
        let progress = SessionPlanProgress.make(plan: plan, appointments: visits, calendar: calendar)

        #expect(progress.completedSessions == 2)
        #expect(progress.currentSessionNumber == 3)
        #expect(!progress.isFinished)
        #expect(progress.steps.map(\.state) == [.done, .done, .current, .upcoming, .upcoming, .upcoming])
    }

    @Test("The next session is suggested the plan's interval after the last one done")
    func nextSuggested() {
        let plan = plan()
        let visits = done(plan, daysAgo: [56, 28])
        let progress = SessionPlanProgress.make(plan: plan, appointments: visits, calendar: calendar)

        // Visits are at 11:00 and the reference "now" is 12:00, so compare days, not instants.
        #expect(progress.nextSuggestedDate.map { calendar.isDate($0, inSameDayAs: TestClock.days(0)) } == true)
        #expect(progress.steps[3].date.map { calendar.isDate($0, inSameDayAs: TestClock.days(28)) } == true)
    }

    @Test("Before any session the first one is suggested on the plan's start date")
    func beforeTheFirst() {
        let plan = plan()
        let progress = SessionPlanProgress.make(plan: plan, appointments: [], calendar: calendar)

        #expect(progress.currentSessionNumber == 1)
        #expect(progress.nextSuggestedDate == plan.startDate)
    }

    @Test("All sessions done finishes the plan: no current session, no next date")
    func finished() {
        let plan = plan()
        let visits = done(plan, daysAgo: [150, 125, 100, 75, 50, 25])
        let progress = SessionPlanProgress.make(plan: plan, appointments: visits, calendar: calendar)

        #expect(progress.isFinished)
        #expect(progress.currentSessionNumber == nil)
        #expect(progress.nextSuggestedDate == nil)
    }

    @Test("Only completed visits of this plan count")
    func onlyThisPlanAndCompleted() {
        let plan = plan()
        let cancelled = makeAppointment(clientID: clientID, daysFromNow: -20, status: .cancelled, cancelledBy: .client,
                                        sessionPlanID: plan.id)
        let otherPlan = makeAppointment(clientID: clientID, daysFromNow: -10, sessionPlanID: UUID())
        let progress = SessionPlanProgress.make(plan: plan, appointments: [cancelled, otherPlan], calendar: calendar)

        #expect(progress.completedSessions == 0)
    }

    @Test("More visits than sessions never go past the total")
    func capped() {
        let plan = SessionPlan(id: UUID(), clientID: clientID, name: "Short", totalSessions: 2, intervalWeeks: 2,
                               startDate: TestClock.days(-60), remindToRebook: false)
        let progress = SessionPlanProgress.make(plan: plan, appointments: done(plan, daysAgo: [40, 30, 20, 10]),
                                                calendar: calendar)

        #expect(progress.completedSessions == 2)
        #expect(progress.isFinished)
    }

    // MARK: - Booked sessions, recorded visits, sessions done before (D62-9)

    private func mark(
        _ plan: SessionPlan?, daysAgo: Int, appointmentID: UUID? = nil, status: RecordStatus = .finalized
    ) -> RecordMark {
        RecordMark(TreatmentRecord(
            clientID: clientID, appointmentID: appointmentID, serviceName: "Glow Facial",
            createdAt: TestClock.days(-daysAgo), status: status, sessionPlanID: plan?.id
        ))
    }

    @Test("A linked booking that still holds its time is the session booked; the one after it is the one to book")
    func bookedSession() throws {
        let plan = plan()
        let next = makeAppointment(clientID: clientID, daysFromNow: 7, status: .booked, sessionPlanID: plan.id)
        let progress = SessionPlanProgress.make(
            plan: plan, appointments: done(plan, daysAgo: [28]) + [next], calendar: calendar
        )

        #expect(progress.completedSessions == 1)
        #expect(progress.bookedSessions == 1)
        #expect(progress.steps.map(\.state) == [.done, .booked, .current, .upcoming, .upcoming, .upcoming])
        #expect(progress.currentSessionNumber == 2)
        #expect(progress.sessionToBook == 3)
        #expect(progress.sessionNumber(ofAppointment: next.id) == 2)
        // The session to book is suggested the plan's interval after the booked one.
        let suggested = try #require(progress.nextSuggestedDate)
        #expect(calendar.isDate(suggested, inSameDayAs: TestClock.days(35)))
    }

    @Test("A visit she recorded for the plan with no booking counts as a session, by its record")
    func recordedWalkIn() {
        let plan = plan()
        let walkIn = mark(plan, daysAgo: 10)
        let progress = SessionPlanProgress.make(plan: plan, appointments: [], marks: [walkIn], calendar: calendar)

        #expect(progress.completedSessions == 1)
        #expect(progress.sessionNumber(ofRecord: walkIn.id) == 1)
        #expect(progress.steps[0].recordID == walkIn.id)
    }

    @Test("A booking and its record linked to the plan count once")
    func bookingAndRecordCountOnce() {
        let plan = plan()
        let visit = makeAppointment(clientID: clientID, daysFromNow: -10, sessionPlanID: plan.id)
        let record = mark(plan, daysAgo: 10, appointmentID: visit.id)
        let progress = SessionPlanProgress.make(
            plan: plan, appointments: [visit], marks: [record], calendar: calendar
        )

        #expect(progress.completedSessions == 1)
        #expect(progress.sessionNumber(ofAppointment: visit.id) == 1)
    }

    @Test("A finalized record for a booking not marked completed yet makes it a session done, not a booked one")
    func recordOfAnOpenBooking() {
        let plan = plan()
        let visit = makeAppointment(clientID: clientID, daysFromNow: 0, status: .confirmed, sessionPlanID: plan.id)
        let progress = SessionPlanProgress.make(
            plan: plan, appointments: [visit], marks: [mark(plan, daysAgo: 0, appointmentID: visit.id)],
            calendar: calendar
        )

        #expect(progress.completedSessions == 1)
        #expect(progress.bookedSessions == 0)
        #expect(progress.steps[0].state == .done)
    }

    @Test("A draft record, or a record of another plan, does not count")
    func draftsAndOtherPlansDoNotCount() {
        let plan = plan()
        let marks = [mark(plan, daysAgo: 5, status: .draft), mark(self.plan(), daysAgo: 6), mark(nil, daysAgo: 7)]
        let progress = SessionPlanProgress.make(plan: plan, appointments: [], marks: marks, calendar: calendar)

        #expect(progress.completedSessions == 0)
    }

    @Test("Sessions done before the plan was written count first, without a date")
    func sessionsBefore() {
        var plan = plan()
        plan.sessionsBefore = 2
        let progress = SessionPlanProgress.make(plan: plan, appointments: done(plan, daysAgo: [14]), calendar: calendar)

        #expect(progress.completedSessions == 3)
        #expect(progress.steps.prefix(2).allSatisfy { $0.state == .done && $0.date == nil })
        #expect(progress.steps[2].date.map { calendar.isDate($0, inSameDayAs: TestClock.days(-14)) } == true)
        #expect(progress.currentSessionNumber == 4)
    }

    @Test("Sessions done before and no visit yet: the next one is suggested on the plan's start")
    func sessionsBeforeOnly() {
        var plan = plan()
        plan.sessionsBefore = 3
        let progress = SessionPlanProgress.make(plan: plan, appointments: [], calendar: calendar)

        #expect(progress.sessionToBook == 4)
        #expect(progress.nextSuggestedDate == plan.startDate)
    }
}
