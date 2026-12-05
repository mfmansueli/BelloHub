//
//  PublishServiceOptionsPayloadTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// What the page carries of options (D183), packages (D184) and the category order (D182). A catalog that uses none
/// of them publishes exactly what it did before.
@Suite("PublishPayloads: options and packages")
struct PublishServiceOptionsPayloadTests {
    private let now = TestClock.now
    private let drainage = Service(name: "Drainage", category: "Body", durationMinutes: 60, priceAmount: 150,
                                   position: 0, timing: VisitTiming(cleanupMinutes: 10))

    private func json(_ value: some Encodable) throws -> Data {
        try CallableJSON.encoder.encode(value)
    }

    private func makeLaser(display: PriceDisplay = .show) -> Service {
        Service(
            name: "Laser", category: "Hair removal", durationMinutes: 60, priceAmount: 999, priceDisplay: display,
            position: 1,
            options: [
                ServiceOption(name: "Upper lip", minutes: 15, priceAmount: 60, position: 1),
                ServiceOption(name: "Underarm", minutes: 10, priceAmount: 40, position: 0)
            ],
            optionChoice: .oneOrMore
        )
    }

    private func makePackage(of service: Service) -> Service {
        Service(name: "10 drainages", category: "Body", durationMinutes: 1, priceAmount: 1_200, position: 2,
                kind: .package, package: PackageTerms(serviceID: service.id, sessions: 10, intervalWeeks: 1))
    }

    @Test("A service with options sends them in her order, its shortest one as its length and its from price")
    func options() throws {
        let sent = PublishPayloads.profile(makePublishInputs(services: [makeLaser()]), now: now).profile.services
        let laser = try #require(sent.first)
        #expect(laser.options?.map(\.name) == ["Underarm", "Upper lip"])
        #expect(laser.options?.map(\.price) == [40, 60])
        #expect(laser.optionChoice == "oneOrMore")
        #expect(laser.durationMinutes == 10)
        #expect(laser.price == .init(display: "startingFrom", amount: 40))
    }

    @Test("Hidden or on-request prices send no option price")
    func hiddenPrices() {
        for display in [PriceDisplay.hide, .onRequest] {
            let sent = PublishPayloads.profile(makePublishInputs(services: [makeLaser(display: display)]), now: now)
            #expect(sent.profile.services.first?.options?.allSatisfy { $0.price == nil } == true)
        }
    }

    @Test("A package sends its terms and its service's length; without its service on the page it is left out")
    func package() {
        let sent = PublishPayloads.profile(
            makePublishInputs(services: [drainage, makePackage(of: drainage)]), now: now
        ).profile.services
        #expect(sent.count == 2)
        #expect(sent.last?.kind == "package")
        #expect(sent.last?.package == .init(serviceId: drainage.id.uuidString.lowercased(), sessions: 10,
                                            intervalWeeks: 1))
        #expect(sent.last?.durationMinutes == 60 && sent.last?.cleanupMinutes == 10)
        var off = drainage
        off.isActive = false
        // Another active service keeps the page from falling back to the whole catalog (a page needs one service).
        let alone = PublishPayloads.profile(
            makePublishInputs(services: [off, makeLaser(), makePackage(of: drainage)]), now: now
        ).profile.services
        #expect(alone.count == 1 && alone.allSatisfy { $0.kind == nil })
    }

    @Test("The category order goes only once she ordered them, with every category of her services")
    func categoryOrder() {
        var inputs = makePublishInputs(services: [drainage, makeLaser()])
        #expect(PublishPayloads.profile(inputs, now: now).profile.categoryOrder == nil)
        inputs.profile.categoryOrder = ["Hair removal"]
        #expect(PublishPayloads.profile(inputs, now: now).profile.categoryOrder == ["Hair removal", "Body"])
    }

    @Test("A catalog without options or packages sends none of the new keys")
    func unchanged() throws {
        let data = try json(PublishPayloads.profile(makePublishInputs(), now: now))
        let text = try #require(String(bytes: data, encoding: .utf8))
        for key in ["options", "optionChoice", "\"kind\"", "\"package\"", "categoryOrder"] {
            #expect(!text.contains(key), "\(key) appeared")
        }
    }

    @Test("Options, packages and the order satisfy the backend's published schema")
    func contract() throws {
        var inputs = makePublishInputs(services: [drainage, makeLaser(), makePackage(of: drainage)])
        inputs.profile.categoryOrder = ["Body"]
        let page = try ServerContract.violations(of: json(PublishPayloads.profile(inputs, now: now)),
                                                 for: "publishProfile")
        for problem in page { Issue.record(Comment(rawValue: problem)) }
    }
}
