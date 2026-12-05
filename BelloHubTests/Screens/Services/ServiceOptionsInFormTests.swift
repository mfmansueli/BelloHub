//
//  ServiceOptionsInFormTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// A service with options through the form (D183): what is stored, what the list row says and how its price reads.
@Suite("Service options in the form")
struct ServiceOptionsInFormTests {
    private let english = Locale(identifier: "en_US")

    private func makeDraft() -> ServiceDraft {
        var draft = ServiceDraft()
        draft.name = "Laser hair removal"
        draft.priceText = "not read with options"
        draft.options = [
            ServiceOption(name: "Underarm", minutes: 15, priceAmount: 60, position: 0),
            ServiceOption(name: "Upper lip", minutes: 10, priceAmount: 40, position: 1)
        ]
        draft.optionChoice = .oneOrMore
        return ServiceRules.fittingOptions(draft)
    }

    @Test("With options the hidden price is not checked, and the service keeps the shortest and lowest")
    func build() throws {
        let draft = makeDraft()
        #expect(draft.minutes == 10)
        #expect(ServiceRules.issues(in: draft, among: [], locale: english).isEmpty)
        let service = try #require(ServiceRules.build(draft, among: [], locale: english))
        #expect(service.options?.count == 2)
        #expect(service.optionChoice == .oneOrMore)
        #expect(service.durationMinutes == 10)
        #expect(service.priceAmount == 40)
        #expect(ServiceDraft(service, locale: english).options == service.options)
    }

    @Test("A service without options stores none")
    func plain() throws {
        var draft = ServiceDraft()
        draft.name = "Facial"
        draft.priceText = "120"
        let service = try #require(ServiceRules.build(draft, among: [], locale: english))
        #expect(service.options == nil && service.optionChoice == nil)
    }

    @Test("The row says how many options, sessions or minutes")
    func rowDetail() throws {
        let service = try #require(ServiceRules.build(makeDraft(), among: [], locale: english))
        #expect(ServiceRowDetail(service) == .options(2))
        #expect(ServiceRowDetail(Service(name: "Facial", durationMinutes: 45)) == .minutes(45))
        var package = Service(name: "Drain", durationMinutes: 60, kind: .package)
        package.package = PackageTerms(serviceID: UUID(), sessions: 10, intervalWeeks: 1)
        #expect(ServiceRowDetail(package) == .sessions(10))
    }

    @Test("A service with options shows From its lowest option")
    func priceLine() throws {
        let service = try #require(ServiceRules.build(makeDraft(), among: [], locale: english))
        #expect(ServicePriceLine(service) == .startingFrom(40))
    }

    @Test("A package does not take a service's name")
    func packageNames() {
        var package = Service(name: "Drain", durationMinutes: 60, kind: .package)
        package.package = PackageTerms(serviceID: UUID(), sessions: 10, intervalWeeks: 1)
        #expect(ServiceRules.nameCheck("Drain", among: [package]) == .accepted("Drain"))
    }
}
