//
//  FollowUpPlannerRecordsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The records' part of the return rules (WORK-02): a visit she recorded with no booking counts as the last visit,
/// and the "Come back in N weeks" she chose on a record sets the return instead of the service's interval.
@Suite("FollowUpPlanner records")
struct FollowUpPlannerRecordsTests {
    private let calendar = TestClock.calendar()
    private let service = makeService(followUpWeeks: 4)

    private func due(
        _ client: Client, _ appointments: [Appointment], marks: [RecordMark], services: [Service]? = nil
    ) -> [FollowUp] {
        FollowUpPlanner.dueFollowUps(clients: [client], appointments: appointments, services: services ?? [service],
                                     marks: marks, now: TestClock.now, calendar: calendar)
    }

    private func booked(_ client: Client, daysAgo: Int, serviceID: UUID? = nil) -> Appointment {
        makeAppointment(clientID: client.id, daysFromNow: -daysAgo, serviceID: serviceID ?? service.id)
    }

    private func mark(
        _ client: Client, daysAgo: Int, appointmentID: UUID? = nil, returnWeeks: Int? = nil,
        status: RecordStatus = .finalized, performedDaysAgo: Int? = nil
    ) -> RecordMark {
        RecordMark(TreatmentRecord(
            clientID: client.id, appointmentID: appointmentID, serviceID: service.id, serviceName: "Glow Facial",
            createdAt: TestClock.days(-daysAgo), performedAt: performedDaysAgo.map { TestClock.days(-$0) },
            status: status, returnWeeks: returnWeeks
        ))
    }

    @Test("A visit she recorded with no booking, later than the last booking, is the last visit")
    func walkInIsTheLastVisit() {
        let client = makeClient()

        #expect(due(client, [booked(client, daysAgo: 40)], marks: [mark(client, daysAgo: 10)]).isEmpty)
    }

    @Test("A client seen only as a walk-in is due after her service's interval")
    func walkInOnlyClientBecomesDue() {
        let client = makeClient()
        let result = due(client, [], marks: [mark(client, daysAgo: 30)])

        #expect(result.count == 1)
        #expect(result.first?.daysSinceLastVisit == 30)
        #expect(result.first?.intervalWeeks == 4)
    }

    @Test("The visit day she set on the record counts, not the day she wrote it")
    func walkInUsesThePerformedDay() {
        let client = makeClient()
        let result = due(client, [], marks: [mark(client, daysAgo: 2, performedDaysAgo: 29)])

        #expect(result.first?.daysSinceLastVisit == 29)
    }

    @Test("A draft is not a visit yet")
    func draftIsNotAVisit() {
        let client = makeClient()

        #expect(due(client, [], marks: [mark(client, daysAgo: 40, status: .draft)]).isEmpty)
        #expect(due(client, [booked(client, daysAgo: 40)], marks: [mark(client, daysAgo: 5, status: .draft)])
            .count == 1)
    }

    @Test("The weeks she chose on the visit's record replace the service's interval",
          arguments: [(55, false), (56, true)])
    func chosenWeeksReplaceTheService(daysAgo: Int, isDue: Bool) {
        let client = makeClient()
        let visit = booked(client, daysAgo: daysAgo)
        let result = due(client, [visit], marks: [mark(client, daysAgo: daysAgo, appointmentID: visit.id,
                                                       returnWeeks: 8)])

        #expect(result.isEmpty == !isDue)
        if isDue { #expect(result.first?.intervalWeeks == 8) }
    }

    @Test("A chosen return makes her due even when the service has no interval")
    func chosenWeeksWithoutServiceInterval() {
        let client = makeClient()
        let plain = makeService(followUpWeeks: nil)
        let visit = booked(client, daysAgo: 15, serviceID: plain.id)
        let result = due(client, [visit], marks: [mark(client, daysAgo: 15, appointmentID: visit.id, returnWeeks: 2)],
                         services: [plain])

        #expect(result.count == 1)
    }

    @Test("A walk-in's chosen return decides for that walk-in")
    func walkInChosenWeeks() {
        let client = makeClient()

        #expect(due(client, [], marks: [mark(client, daysAgo: 20, returnWeeks: 2)]).first?.intervalWeeks == 2)
        #expect(due(client, [], marks: [mark(client, daysAgo: 20, returnWeeks: 6)]).isEmpty)
    }

    @Test("A walk-in after a long absence takes her off the win-back list")
    func walkInLeavesWinBack() {
        let client = makeClient()
        let old = booked(client, daysAgo: 90)
        let away = FollowUpPlanner.winBack(clients: [client], appointments: [old], now: TestClock.now,
                                           calendar: calendar)
        let back = FollowUpPlanner.winBack(clients: [client], appointments: [old], marks: [mark(client, daysAgo: 7)],
                                           now: TestClock.now, calendar: calendar)

        #expect(away.count == 1)
        #expect(back.isEmpty)
    }

    @Test("A long return interval moves 'not back' to a month after the return was due (WORK-27)")
    func winBackWaitsForALongReturn() {
        let client = makeClient()
        let old = booked(client, daysAgo: 70)
        #expect(FollowUpPlanner.winBackThreshold(returnWeeks: nil) == 60)
        #expect(FollowUpPlanner.winBackThreshold(returnWeeks: 4) == 60)
        #expect(FollowUpPlanner.winBackThreshold(returnWeeks: 12) == 114)

        let short = FollowUpPlanner.winBack(clients: [client], appointments: [old], now: TestClock.now,
                                            calendar: calendar)
        #expect(short.first?.thresholdDays == 60)
        let chosen = mark(client, daysAgo: 70, appointmentID: old.id, returnWeeks: 12)
        let chosenLong = FollowUpPlanner.winBack(
            clients: [client], appointments: [old], marks: [chosen], now: TestClock.now, calendar: calendar
        )
        #expect(chosenLong.isEmpty, "not even due yet: 12 weeks is 84 days")
    }
}
