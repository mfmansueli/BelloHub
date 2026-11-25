//
//  AppointmentEditRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D62-7 (WORK-07): a booked visit is editable until it is completed; the private note stays hers.
@Suite("AppointmentEditRules")
struct AppointmentEditRulesTests {
    private let start = TestClock.date("2026-10-02 15:00")

    private func makeVisit(
        status: AppointmentStatus = .booked, bookingID: String? = nil, minutes: Int = 60, startsAt: Date? = nil
    ) -> Appointment {
        let begin = startsAt ?? start
        var visit = Appointment(
            clientID: UUID(), serviceID: UUID(), serviceName: "Glow Facial", startsAt: begin,
            endsAt: begin.addingTimeInterval(TimeInterval(minutes * 60)), totalMinutes: minutes, status: status,
            createdAt: begin.addingTimeInterval(-86_400)
        )
        visit.bookingID = bookingID
        return visit
    }

    private func makeService(minutes: Int = 90) -> Service {
        Service(name: "Deep Cleansing", durationMinutes: minutes)
    }

    @Test("Booked and confirmed visits are editable; completed, cancelled and no-show visits are history",
          arguments: [(AppointmentStatus.booked, true), (.confirmed, true), (.completed, false), (.cancelled, false),
                      (.noShow, false)])
    func editableUntilClosed(status: AppointmentStatus, editable: Bool) {
        #expect(AppointmentEditRules.canEdit(makeVisit(status: status)) == editable)
    }

    @Test("A new service changes the name, the length and the end; the start stays")
    func serviceChange() {
        let visit = makeVisit()
        let service = makeService(minutes: 90)

        let edited = AppointmentEditRules.edited(visit, service: service, note: "")

        #expect(edited.serviceID == service.id && edited.serviceName == "Deep Cleansing")
        #expect(edited.totalMinutes == 90 && edited.serviceMinutes == 90)
        #expect(edited.startsAt == visit.startsAt && edited.endsAt == visit.startsAt.addingTimeInterval(90 * 60))
    }

    @Test("A visit the booking site knows can change its service too (WORK-07); guests it booked count in the length")
    func linkVisitChangesItsService() {
        var visit = makeVisit(bookingID: "b1")
        visit.guestCount = 1

        let edited = AppointmentEditRules.edited(visit, service: makeService(minutes: 90), note: "  Bring the serum  ")

        #expect(AppointmentEditRules.canChangeService(visit))
        #expect(edited.serviceName == "Deep Cleansing" && edited.totalMinutes == 180)
        #expect(edited.privateNote == "Bring the serum")
    }

    @Test("A blank note is stored as none, and leaving everything as it was is no change")
    func noteAndChanges() {
        var visit = makeVisit()
        visit.privateNote = "Old"

        #expect(AppointmentEditRules.edited(visit, service: nil, note: "   ").privateNote == nil)
        #expect(!AppointmentEditRules.changes(visit, service: nil, note: "Old"))
        #expect(AppointmentEditRules.changes(visit, service: nil, note: "New"))
    }

    @Test("A longer service that runs into the next visit overlaps it; one that ends as the next starts does not")
    func overlaps() {
        let visit = makeVisit()
        let next = makeVisit(startsAt: start.addingTimeInterval(75 * 60))
        let cancelled = makeVisit(status: .cancelled, startsAt: start.addingTimeInterval(60 * 60))

        let longer = AppointmentEditRules.edited(visit, service: makeService(minutes: 90), note: "")
        let exact = AppointmentEditRules.edited(visit, service: makeService(minutes: 75), note: "")

        #expect(AppointmentEditRules.overlaps(longer, among: [visit, next, cancelled]).map(\.id) == [next.id])
        #expect(AppointmentEditRules.overlaps(exact, among: [visit, next, cancelled]).isEmpty)
    }
}
