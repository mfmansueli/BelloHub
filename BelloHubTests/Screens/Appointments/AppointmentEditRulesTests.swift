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

    @Test("D278: a note the client wrote stays hers until the professional changes its words")
    func clientNoteMark() {
        var visit = makeVisit()
        visit.privateNote = "First time"
        visit.noteByClient = true
        let same = AppointmentEditRules.Change(service: nil, addOns: [], guests: [], note: " First time ")
        #expect(AppointmentEditRules.edited(visit, change: same).isNoteByClient)
        let changed = AppointmentEditRules.Change(service: nil, addOns: [], guests: [], note: "Bring a sample")
        let edited = AppointmentEditRules.edited(visit, change: changed)
        #expect(edited.privateNote == "Bring a sample" && !edited.isNoteByClient && edited.noteByClient == nil)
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

    // MARK: - Add-ons and guests (WORK-07)

    private func change(
        _ visit: Appointment, addOns: [AppointmentAddOn]? = nil, guests: [String]? = nil
    ) -> AppointmentEditRules.Change {
        AppointmentEditRules.Change(
            service: nil, addOns: addOns ?? visit.addOns,
            guests: guests ?? AppointmentEditRules.guestFields(of: visit), note: ""
        )
    }

    @Test("A visit she added by hand takes new add-ons and guests, and the length and the end follow")
    func extrasChangeTheLength() {
        var visit = makeVisit(minutes: 60)
        visit.serviceMinutes = 60
        let tint = AppointmentAddOn(addOnID: UUID(), name: "Eyebrow tint", minutes: 15)

        let edited = AppointmentEditRules.edited(visit, change: change(visit, addOns: [tint], guests: [" Carla "]))

        #expect(AppointmentEditRules.canChangeExtras(visit))
        #expect(edited.addOns == [tint] && edited.guests == ["Carla"])
        #expect(edited.totalMinutes == 60 + 15 + 60)
        #expect(edited.endsAt == visit.startsAt.addingTimeInterval(135 * 60) && edited.startsAt == visit.startsAt)
    }

    @Test("An older visit without the service's minutes works them out from its length")
    func baseMinutesOfAnOlderVisit() {
        let tint = AppointmentAddOn(addOnID: UUID(), name: "Eyebrow tint", minutes: 15)
        var visit = makeVisit(minutes: 75)
        visit.addOns = [tint]
        #expect(AppointmentEditRules.baseMinutes(of: visit) == 60)
        let edited = AppointmentEditRules.edited(visit, change: change(visit, addOns: []))
        #expect(edited.totalMinutes == 60)
    }

    @Test("A link visit changes its add-ons and guests too, and the booking site hears of it (updateBookingByOwner)")
    func linkVisitChangesItsExtras() throws {
        var visit = makeVisit(bookingID: "bk-1", minutes: 120)
        visit.guestCount = 1
        let tint = AppointmentAddOn(addOnID: UUID(), name: "Eyebrow tint", minutes: 15)
        #expect(AppointmentEditRules.canChangeExtras(visit))
        #expect(AppointmentEditRules.guestFields(of: visit) == [""])

        let edited = AppointmentEditRules.edited(visit, change: change(visit, addOns: [tint], guests: ["", "Bia"]))
        #expect(edited.addOns == [tint] && edited.numberOfGuests == 2 && edited.totalMinutes > 120)
        #expect(!AppointmentEditRules.changes(visit, change: change(visit, guests: [""])))
        guard case .serviceChanged(let sent) = try #require(LinkVisitChange.change(from: visit, to: edited)) else {
            Issue.record("the new add-ons and guests were not sent")
            return
        }
        #expect(sent.addOns.map(\.name) == ["Eyebrow tint"] && sent.guestCount == 2)
    }

    @Test("A plan link is set or cleared only when she chose one, and the length never moves for it (FT-02)")
    func planLink() {
        var visit = makeVisit(bookingID: "bk-1")
        let plan = UUID()
        var linking = change(visit)
        linking.plan = .set(plan)

        let linked = AppointmentEditRules.edited(visit, change: linking)
        #expect(linked.sessionPlanID == plan && linked.endsAt == visit.endsAt)
        #expect(AppointmentEditRules.changes(visit, change: linking))
        #expect(LinkVisitChange.change(from: visit, to: linked) == nil)

        visit.sessionPlanID = plan
        #expect(AppointmentEditRules.edited(visit, change: change(visit)).sessionPlanID == plan, "keep")
        var clearing = change(visit)
        clearing.plan = .set(nil)
        #expect(AppointmentEditRules.edited(visit, change: clearing).sessionPlanID == nil)
    }

    @Test("Nothing changed is no change")
    func noChange() {
        var visit = makeVisit()
        visit.guests = ["Carla"]
        visit.totalMinutes = 120
        #expect(!AppointmentEditRules.changes(visit, change: change(visit)))
    }
}
