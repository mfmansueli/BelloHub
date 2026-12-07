//
//  ServiceDuplicateRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ServiceDuplicateRules")
struct ServiceDuplicateRulesTests {
    @Test("One name in any case or accent is one group; the first switched-on copy stays")
    func groups() {
        var off = makeService(name: "Sobrancelha")
        off.isActive = false
        var on = makeService(name: "sobrancelha ")
        on.position = 1
        var third = makeService(name: "SOBRANCELHA")
        third.position = 2
        var single = makeService(name: "Lash lift")
        single.position = 3

        let groups = ServiceDuplicateRules.groups(in: [single, third, on, off])

        #expect(groups.count == 1)
        #expect(groups.first?.kept.id == on.id)
        #expect(Set(groups.first?.extras.map(\.id) ?? []) == [off.id, third.id])
    }

    @Test("A service and a package with one name are not copies")
    func packageIsAnotherThing() {
        let service = makeService(name: "Brows")
        let package = Service(id: UUID(), name: "Brows", durationMinutes: 45, kind: .package,
                              package: PackageTerms(serviceID: service.id, sessions: 4, intervalWeeks: 3))
        #expect(ServiceDuplicateRules.groups(in: [service, package]).isEmpty)
    }

    @Test("Tags: the first in her order stays")
    func tags() {
        let first = BelloHub.Tag(id: UUID(), name: "VIP", colorToken: "rose", position: 0)
        let copy = BelloHub.Tag(id: UUID(), name: "vip", colorToken: "sage", position: 1)
        let groups = TagDuplicateRules.groups(in: [copy, first])
        #expect(groups.map(\.kept.id) == [first.id])
        #expect(groups.first?.extras.map(\.id) == [copy.id])
    }

    @Test("A booking whose service id is no longer there finds the service of the same name")
    func bookingLookup() {
        let kept = makeService(name: "Brazilian Glow")
        let lookup = BookingServiceLookup(services: [kept])
        var booking = makeIncomingBooking()
        booking.serviceId = UUID().uuidString
        #expect(lookup.serviceID(for: booking) == kept.id)
        booking.serviceId = kept.id.uuidString
        #expect(lookup.serviceID(for: booking) == kept.id)
        booking.serviceId = "manual"
        #expect(lookup.serviceID(for: booking) == nil)
    }
}
