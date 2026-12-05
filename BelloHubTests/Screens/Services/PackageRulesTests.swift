//
//  PackageRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PackageRules")
struct PackageRulesTests {
    private let english = Locale(identifier: "en_US")
    private let drainID = UUID()

    private func makeServices() -> [Service] {
        [Service(id: drainID, name: "Drainage", category: "Body", durationMinutes: 60, priceAmount: 140)]
    }

    private func makeDraft(sessions: Int = 10, price: String = "1200") -> PackageDraft {
        var draft = PackageDraft()
        draft.serviceID = drainID
        draft.sessions = sessions
        draft.intervalWeeks = 1
        draft.priceText = price
        return draft
    }

    @Test("A package needs a service and a valid price")
    func issues() {
        var draft = makeDraft()
        draft.serviceID = nil
        #expect(PackageRules.issues(in: draft, among: makeServices(), locale: english) == [.noService])
        #expect(PackageRules.issues(in: makeDraft(price: "abc"), among: makeServices(), locale: english)
            == [.priceInvalid])
    }

    @Test("The draft becomes a package of the service, with its name and length")
    func build() throws {
        let package = try #require(PackageRules.build(makeDraft(), among: makeServices(), locale: english))
        #expect(package.isPackage)
        #expect(package.name == "Drainage")
        #expect(package.durationMinutes == 60)
        #expect(package.priceAmount == 1200)
        #expect(package.package == PackageTerms(serviceID: drainID, sessions: 10, intervalWeeks: 1))
    }

    @Test("Two packages of one service with as many sessions are refused")
    func duplicate() throws {
        let existing = try #require(PackageRules.build(makeDraft(), among: makeServices(), locale: english))
        let services = makeServices() + [existing]
        #expect(PackageRules.issues(in: makeDraft(), among: services, locale: english) == [.duplicate])
        #expect(PackageRules.issues(in: makeDraft(sessions: 5), among: services, locale: english).isEmpty)
        #expect(PackageRules.issues(in: makeDraft(), among: services, editing: existing.id, locale: english).isEmpty)
    }

    @Test("A package's title follows a rename of its service")
    func title() throws {
        let package = try #require(PackageRules.build(makeDraft(), among: makeServices(), locale: english))
        var renamed = makeServices()
        renamed[0].name = "Lymphatic drainage"
        #expect(PackageRules.title(of: package, among: renamed) == "Lymphatic drainage")
        #expect(PackageRules.title(of: package, among: []) == "Drainage")
    }

    @Test("A package is never offered as the service of another package")
    func bases() throws {
        let package = try #require(PackageRules.build(makeDraft(), among: makeServices(), locale: english))
        #expect(PackageRules.baseServices(among: makeServices() + [package]).map(\.id) == [drainID])
    }
}
