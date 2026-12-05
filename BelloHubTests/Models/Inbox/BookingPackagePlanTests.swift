//
//  BookingPackagePlanTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D184: a package booked on the page gives the client one treatment plan, linked to the first visit, and a later
/// sync never makes a second one.
@Suite("BookingPackagePlan")
struct BookingPackagePlanTests {
    private let facial = Service(name: "Glow Facial", durationMinutes: 60)

    private func makePackageBooking(id: String = "bk-pkg", sessions: Int = 10, weeks: Int = 2) -> IncomingBooking {
        var booking = makeIncomingBooking(id: id, status: .confirmed, minutes: 60)
        booking.package = IncomingBookingPackage(
            serviceId: facial.id.uuidString.lowercased(), sessions: sessions, intervalWeeks: weeks
        )
        return booking
    }

    @Test("A package booked for the first time makes one plan, and the new visit is its first session")
    func newPackage() throws {
        let booking = makePackageBooking()
        let plan = BookingImporter.plan(
            bookings: [booking], appointments: [], clients: [], services: [facial], now: TestClock.now
        )
        let sessionPlan = try #require(plan.sessionPlans.first)
        #expect(plan.sessionPlans.count == 1)
        #expect(sessionPlan.serviceID == facial.id && sessionPlan.serviceName == "Glow Facial")
        #expect(sessionPlan.totalSessions == 10 && sessionPlan.intervalWeeks == 2)
        #expect(sessionPlan.startDate == booking.startsAt && sessionPlan.remindToRebook)
        #expect(sessionPlan.clientID == plan.newClients.first?.id)
        #expect(plan.appointments.first?.sessionPlanID == sessionPlan.id)
    }

    @Test("A booking already in her agenda makes no plan again")
    func resync() {
        let booking = makePackageBooking()
        let first = BookingImporter.plan(
            bookings: [booking], appointments: [], clients: [], services: [facial], now: TestClock.now
        )
        let again = BookingImporter.plan(
            bookings: [booking], appointments: first.appointments, clients: first.newClients, services: [facial],
            now: TestClock.now
        )
        #expect(again.sessionPlans.isEmpty)
    }

    @Test("The plan's id comes from the booking, so a repeated first sync rebuilds the same plan")
    func stableID() {
        #expect(BookingPackagePlan.id(forBooking: "bk-pkg") == BookingPackagePlan.id(forBooking: "bk-pkg"))
        #expect(BookingPackagePlan.id(forBooking: "bk-pkg") != BookingPackagePlan.id(forBooking: "bk-other"))
    }

    @Test("A plain booking makes no plan")
    func plainBooking() {
        let plan = BookingImporter.plan(
            bookings: [makeIncomingBooking(status: .confirmed)], appointments: [], clients: [], services: [facial],
            now: TestClock.now
        )
        #expect(plan.sessionPlans.isEmpty)
        #expect(plan.appointments.first?.sessionPlanID == nil)
    }

    @Test("A service deleted since keeps the booked name, and odd sizes stay in the plan's range")
    func missingService() {
        let booking = makePackageBooking(sessions: 80, weeks: 0)
        let sessionPlan = BookingPackagePlan.plan(for: booking, clientID: UUID(), services: [])
        #expect(sessionPlan?.serviceID == nil && sessionPlan?.serviceName == booking.serviceName)
        #expect(sessionPlan?.totalSessions == PackageTerms.sessionsRange.upperBound)
        #expect(sessionPlan?.intervalWeeks == PackageTerms.intervalWeeksRange.lowerBound)
    }
}
