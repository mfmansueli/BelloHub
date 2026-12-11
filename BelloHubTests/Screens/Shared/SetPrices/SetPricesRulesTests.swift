//
//  SetPricesRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Set prices (V1-V3): which prices it asks for, when Save runs, and what it writes.
@Suite("SetPricesRules")
struct SetPricesRulesTests {
    private let english = Locale(identifier: "en_US")

    private func service(
        _ name: String, position: Int, price: Decimal? = nil, options: [ServiceOption]? = nil
    ) -> Service {
        Service(name: name, durationMinutes: 30, priceAmount: price, position: position, options: options)
    }

    @Test("Only switched-on services waiting for a value, in her order; one row per option without one (D258)")
    func rows() {
        let laser = service("Laser", position: 2, options: [
            ServiceOption(name: "Underarm", minutes: 15, position: 0),
            ServiceOption(name: "Legs", minutes: 60, position: 1)
        ])
        var off = service("Off", position: 3)
        off.isActive = false
        var onRequest = service("Peel", position: 4)
        onRequest.priceDisplay = .onRequest
        let services = [laser, service("Brows", position: 0), service("Henna", position: 1, price: 75), off, onRequest]

        let rows = SetPricesRules.rows(for: services)

        #expect(rows.map(\.serviceName) == ["Brows", "Laser", "Laser"])
        #expect(rows.map(\.optionName) == [nil, "Underarm", "Legs"])
        #expect(rows[1].minutes == 15)
        #expect(Set(rows.map(\.id)).count == 3)
    }

    @Test("Save waits for one price and for no text that is not a number (V2, V3)")
    func canSave() {
        #expect(!SetPricesRules.canSave(SetPricesRules.inputs([:], locale: english)))
        #expect(!SetPricesRules.canSave(SetPricesRules.inputs(["a": ""], locale: english)))
        #expect(SetPricesRules.canSave(SetPricesRules.inputs(["a": "60", "b": ""], locale: english)))
        #expect(!SetPricesRules.canSave(SetPricesRules.inputs(["a": "60", "b": "1oo"], locale: english)))
    }

    @Test("Typed values go into the service or its option; empty rows and other services stay as they were")
    func applying() throws {
        let brows = service("Brows", position: 0)
        let henna = service("Henna", position: 1)
        let laser = service("Laser", position: 2, options: [ServiceOption(name: "Underarm", minutes: 15)])
        let services = [brows, henna, laser]
        let rows = SetPricesRules.rows(for: services)
        let texts = [rows[0].id: "60", rows[1].id: "", rows[2].id: "40,5"]

        let changed = SetPricesRules.applying(
            SetPricesRules.inputs(texts, locale: Locale(identifier: "pt_BR")), rows: rows, to: services
        )

        #expect(changed.map(\.name) == ["Brows", "Laser"])
        #expect(changed[0].priceAmount == 60)
        #expect(try #require(changed[1].options?.first).priceAmount == Decimal(string: "40.5"))
        #expect(changed[1].priceAmount == nil, "with options the value lives on the option")
        #expect(!ServiceValue.isMissing(changed[0]) && !ServiceValue.isMissing(changed[1]))
    }

    @Test("Cancel asks once something is typed; spaces alone are no change (D271)")
    func hasChanges() {
        #expect(!SetPricesRules.hasChanges([:]))
        #expect(!SetPricesRules.hasChanges(["a": "", "b": "  "]))
        #expect(SetPricesRules.hasChanges(["a": "", "b": "60"]))
    }
}
