//
//  HeldNewClientsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("HeldNewClients (D61)")
struct HeldNewClientsTests {
    private let glow = Service(name: "Glow Facial", durationMinutes: 60, priceAmount: 120)
    private let peel = Service(name: "Peel", durationMinutes: 45, priceAmount: 90, priceDisplay: .startingFrom)
    private let consult = Service(name: "Consultation", durationMinutes: 30, priceDisplay: .onRequest)
    private let ana = Client(name: "Ana Costa", phoneE164: "+5511981234410", createdAt: TestClock.now)

    private func makeUsage(_ used: Int, plan: Bool = false) -> RegistrationUsage {
        RegistrationUsage(quota: RegistrationQuota(ledgerCount: used, hasActivePlan: plan))
    }

    private func makeRequest(
        _ id: String, phone: String, service: Service, guests: Int = 0, minutesAgo: Double = 10
    ) -> IncomingBooking {
        IncomingBooking(
            id: id, status: .pendingApproval, pendingReason: .freeRegistrationsUsed,
            serviceId: service.id.uuidString.lowercased(), serviceName: service.name,
            durationMinutes: service.durationMinutes, guestCount: guests,
            startsAt: TestClock.days(3), endsAt: TestClock.days(3).addingTimeInterval(3_600), timeZoneID: "UTC",
            client: .init(name: "Someone", phone: phone, email: nil, locale: "pt-BR"),
            createdAt: TestClock.now.addingTimeInterval(-minutesAgo * 60)
        )
    }

    private func makeHeld(
        _ requests: [IncomingBooking], clients: [Client]? = [], usage: RegistrationUsage? = nil,
        planKnown: Bool = true, currency: String = "BRL"
    ) -> HeldNewClients? {
        HeldNewClients.make(
            requests: requests, clients: clients,
            catalog: HeldNewClients.Catalog(services: [glow, peel, consult], currencyCode: currency),
            usage: usage ?? makeUsage(10), planKnown: planKnown
        )
    }

    @Test("Two new phones after the free ten, no plan: two clients, and their prices summed")
    func countAndValue() throws {
        let held = try #require(makeHeld([
            makeRequest("req-b", phone: "+5511977770009", service: glow, minutesAgo: 5),
            makeRequest("req-a", phone: "+5511977770008", service: glow, minutesAgo: 20)
        ]))
        #expect(held.count == 2)
        #expect(held.value == 240)
        #expect(held.requestIDs == ["req-a", "req-b"], "oldest first")
        #expect(held.singleRequestID == nil)
    }

    @Test("Nothing with an active plan, before the plan is known, or before the count is read")
    func noneWithPlanOrUnknown() {
        let requests = [makeRequest("req-a", phone: "+5511977770008", service: glow)]
        #expect(makeHeld(requests, usage: makeUsage(10, plan: true)) == nil)
        #expect(makeHeld(requests, planKnown: false) == nil)
        #expect(makeHeld(requests, usage: .unknown) == nil)
    }

    @Test("Nothing while free registrations are left", arguments: [0, 5, 9])
    func noneWithFreeLeft(used: Int) {
        #expect(makeHeld([makeRequest("req-a", phone: "+5511977770008", service: glow)], usage: makeUsage(used)) == nil)
    }

    @Test("A client she already has is not held: only her requests from new phones count")
    func knownClientsDoNotCount() throws {
        let known = makeRequest("req-ana", phone: " +5511981234410 ", service: glow)
        #expect(makeHeld([known], clients: [ana]) == nil)

        let held = try #require(makeHeld([known, makeRequest("req-new", phone: "+5511977770008", service: peel)],
                                         clients: [ana]))
        #expect(held.count == 1 && held.value == 90 && held.singleRequestID == "req-new")
    }

    @Test("Nothing before her clients were read: an empty list read too early is not 'no clients'")
    func noneBeforeClientsRead() {
        #expect(makeHeld([makeRequest("req-a", phone: "+5511977770008", service: glow)], clients: nil) == nil)
    }

    @Test("Two requests from one new phone are one client, both visits counted")
    func onePhoneTwoRequests() throws {
        let held = try #require(makeHeld([
            makeRequest("req-a", phone: "+5511977770008", service: glow),
            makeRequest("req-b", phone: "+5511977770008", service: peel)
        ]))
        #expect(held.count == 1 && held.value == 210 && held.requestIDs.count == 2)
    }

    @Test("A 'from' price counts its base; a guest adds the service again")
    func fromPriceAndGuests() throws {
        let held = try #require(makeHeld([makeRequest("req-a", phone: "+5511977770008", service: peel, guests: 1)]))
        #expect(held.value == 180)
    }

    @Test("A service with no price, or one not in her catalog, adds nothing; none known at all leaves no value")
    func unknownPrices() throws {
        let stranger = Service(name: "Gone", durationMinutes: 30, priceAmount: 999)
        let mixed = try #require(makeHeld([
            makeRequest("req-a", phone: "+5511977770008", service: consult),
            makeRequest("req-b", phone: "+5511977770007", service: stranger),
            makeRequest("req-c", phone: "+5511977770006", service: glow)
        ]))
        #expect(mixed.count == 3 && mixed.value == 120)

        let none = try #require(makeHeld([
            makeRequest("req-a", phone: "+5511977770008", service: consult),
            makeRequest("req-b", phone: "+5511977770007", service: stranger)
        ]))
        #expect(none.count == 2 && none.value == nil)
        #expect(none.valueText(locale: Locale(identifier: "pt_BR")) == nil)
    }

    @Test("One currency only: the sum is always in her business currency, formatted in the reader's style")
    func herCurrencyOnly() throws {
        let requests = [makeRequest("req-a", phone: "+5511977770008", service: glow)]
        let euros = try #require(makeHeld(requests, currency: "EUR"))
        #expect(euros.currencyCode == "EUR" && euros.value == 120)
        let text = try #require(euros.valueText(locale: Locale(identifier: "de_DE")))
        #expect(text.contains("€") && text.contains("120") && !text.contains(",00"))
        let reais = try #require(makeHeld(requests).flatMap { $0.valueText(locale: Locale(identifier: "pt_BR")) })
        #expect(reais.contains("R$") && reais.contains("120"))
    }

    @Test("A request with no phone is never counted as a new client")
    func noPhone() {
        #expect(makeHeld([makeRequest("req-a", phone: "  ", service: glow)]) == nil)
    }
}
