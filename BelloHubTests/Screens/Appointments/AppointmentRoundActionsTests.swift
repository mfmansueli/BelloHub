//
//  AppointmentRoundActionsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("AppointmentRoundActions")
struct AppointmentRoundActionsTests {
    private let start = TestClock.date("2026-10-01 15:00")

    private func places(
        _ status: AppointmentStatus, minutes: Int, record: AppointmentRecordState = .none, justClosed: Bool = false
    ) -> AppointmentRoundActions {
        let now = start.addingTimeInterval(TimeInterval(minutes * 60))
        var visit = Appointment(
            clientID: UUID(), serviceName: "Glow", startsAt: start, endsAt: start.addingTimeInterval(90 * 60),
            status: status, createdAt: TestClock.days(-3)
        )
        if justClosed { visit.updatedAt = now.addingTimeInterval(-60) }
        return AppointmentRoundActions(AppointmentActionRules.layout(for: visit, record: record, now: now))
    }

    @Test("Ahead of the visit nothing leads: no pinned step, and nothing is to register yet")
    func ahead() {
        let places = places(.booked, minutes: -120)

        #expect(places.round == [.message, .runningLate, .reschedule])
        #expect(places.main == nil)
        #expect(places.rest == [.cancel])
    }

    @Test("While it runs, the record is pinned and Completed takes the place of Late")
    func running() {
        let places = places(.confirmed, minutes: 30)

        #expect(places.round == [.message, .complete, .reschedule])
        #expect(places.main == .registerVisit)
        #expect(places.rest == [.runningLate, .noShow, .cancel])
    }

    @Test("Once it is over, Completed is the pinned one and the record is round")
    func over() {
        let places = places(.confirmed, minutes: 100)

        #expect(places.round == [.registerVisit, .message, .reschedule])
        #expect(places.main == .complete)
        #expect(places.rest == [.noShow, .cancel])
    }

    @Test("A closed visit: the record or a new time is pinned, the message is round and the undo is in the rows")
    func closed() {
        let done = places(.completed, minutes: 200, record: .finalized)
        #expect(done.main == .openRecord)
        #expect(done.round == [.message])
        #expect(places(.completed, minutes: 200, record: .draft).main == .continueRecord)
        let missed = places(.noShow, minutes: 200, justClosed: true)
        #expect(missed.round == [.message])
        #expect(missed.main == .bookAgain)
        #expect(missed.rest == [.undoNoShow])
    }

    @Test("VoiceOver hears the whole title only when the word under the circle is another one")
    @MainActor
    func hints() {
        let english = Locale(identifier: "en")
        #expect(AppointmentAction.message.roundHint(in: english) == nil)
        #expect(AppointmentAction.reschedule.roundHint(in: english) == nil)
        #expect(AppointmentAction.complete.roundHint(in: english) == nil)
        #expect(AppointmentAction.runningLate.roundHint(in: english) != nil)
        #expect(AppointmentAction.registerVisit.roundHint(in: english) != nil)
    }

    @Test("Nothing is lost: every action has one place, four round ones at most, and the main one is not round")
    func nothingIsLost() {
        for status in AppointmentStatus.allCases {
            for record in [AppointmentRecordState.none, .draft, .finalized] {
                for minutes in [-300, -30, 0, 60, 300] {
                    let now = start.addingTimeInterval(TimeInterval(minutes * 60))
                    let visit = Appointment(
                        clientID: UUID(), serviceName: "Glow", startsAt: start,
                        endsAt: start.addingTimeInterval(90 * 60), status: status, createdAt: TestClock.days(-3)
                    )
                    let layout = AppointmentActionRules.layout(for: visit, record: record, now: now)
                    let places = AppointmentRoundActions(layout)
                    let drawn = [places.main].compactMap(\.self) + places.round + places.rest
                    #expect(Set(drawn) == Set(layout.all))
                    #expect(drawn.count == layout.all.count)
                    #expect(places.round.count <= 4)
                    #expect(places.main.map(places.round.contains) != true)
                }
            }
        }
    }
}
