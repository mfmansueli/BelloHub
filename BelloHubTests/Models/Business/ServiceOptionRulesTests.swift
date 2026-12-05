//
//  ServiceOptionRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ServiceOptionRules")
struct ServiceOptionRulesTests {
    private let underarm = ServiceOption(name: "Underarm", minutes: 10, priceAmount: 40, position: 0)
    private let upperLip = ServiceOption(name: "Upper lip", minutes: 15, priceAmount: 60, position: 1)
    private let legs = ServiceOption(name: "Legs", minutes: 40, priceAmount: nil, position: 2)

    private func makeLaser(choice: OptionChoice? = nil, display: PriceDisplay = .show) -> Service {
        Service(name: "Laser hair removal", durationMinutes: 60, priceAmount: 999, priceDisplay: display,
                options: [legs, upperLip, underarm], optionChoice: choice)
    }

    @Test("A plain service keeps its own name, time and price")
    func plainService() {
        let facial = Service(name: "Facial", durationMinutes: 60, priceAmount: 120)
        #expect(!ServiceOptionRules.hasOptions(facial))
        #expect(ServiceOptionRules.composedName(facial, chosen: []) == "Facial")
        #expect(ServiceOptionRules.minutes(facial, chosen: []) == 60)
        #expect(ServiceOptionRules.price(facial, chosen: []) == 120)
        #expect(ServiceOptionRules.fromPrice(facial) == 120)
        #expect(ServiceOptionRules.shortestMinutes(facial) == 60)
        #expect(ServiceOptionRules.snapshot([]) == nil)
        #expect(ServiceOptionRules.isValidChoice([], for: facial))
        #expect(!ServiceOptionRules.isValidChoice([UUID()], for: facial))
    }

    @Test("The composed name lists the options in her order, whatever order they were picked in")
    func composedName() {
        let laser = makeLaser(choice: .oneOrMore)
        let chosen = ServiceOptionRules.chosen([upperLip.id, underarm.id], of: laser)
        #expect(ServiceOptionRules.composedName(laser, chosen: chosen) == "Laser hair removal: Underarm + Upper lip")
        #expect(ServiceOptionRules.composedName(serviceName: "Massage", optionNames: ["60 min"]) == "Massage: 60 min")
    }

    @Test("Times and prices of the chosen options add up; an option with no price adds none")
    func totals() {
        let laser = makeLaser(choice: .oneOrMore)
        #expect(ServiceOptionRules.minutes(laser, chosen: [underarm, upperLip]) == 25)
        #expect(ServiceOptionRules.price(laser, chosen: [underarm, upperLip]) == 100)
        #expect(ServiceOptionRules.price(laser, chosen: [underarm, legs]) == 40)
        #expect(ServiceOptionRules.price(laser, chosen: [legs]) == nil)
        #expect(ServiceOptionRules.shortestMinutes(laser) == 10)
    }

    @Test("The from price is the lowest option, by itself; hidden or on request stays so")
    func fromPrice() {
        #expect(ServiceOptionRules.fromPrice(makeLaser()) == 40)
        #expect(ServiceOptionRules.priceLabel(makeLaser()) == .startingFrom(40))
        #expect(ServiceOptionRules.priceLabel(makeLaser(display: .startingFrom)) == .startingFrom(40))
        #expect(ServiceOptionRules.priceLabel(makeLaser(display: .onRequest)) == .onRequest)
        #expect(ServiceOptionRules.priceLabel(makeLaser(display: .hide)) == .hidden)
        let unpriced = Service(name: "Braids", durationMinutes: 60, options: [legs])
        #expect(ServiceOptionRules.priceLabel(unpriced) == .hidden)
    }

    @Test("One option: exactly one. One or more: at least one. Never none, a stranger or a repeat")
    func choiceRule() {
        let one = makeLaser()
        let many = makeLaser(choice: .oneOrMore)
        #expect(ServiceOptionRules.choice(of: one) == .one)
        #expect(ServiceOptionRules.isValidChoice([underarm.id], for: one))
        #expect(!ServiceOptionRules.isValidChoice([underarm.id, legs.id], for: one))
        #expect(!ServiceOptionRules.isValidChoice([], for: one))
        #expect(ServiceOptionRules.isValidChoice([underarm.id, legs.id], for: many))
        #expect(!ServiceOptionRules.isValidChoice([], for: many))
        #expect(!ServiceOptionRules.isValidChoice([underarm.id, UUID()], for: many))
        #expect(!ServiceOptionRules.isValidChoice([underarm.id, underarm.id], for: many))
    }

    @Test("The visit keeps a copy of each chosen option, in her order")
    func snapshot() {
        let copy = ServiceOptionRules.snapshot([upperLip, underarm])
        #expect(copy?.map(\.name) == ["Underarm", "Upper lip"])
        #expect(copy?.first == AppointmentServiceOption(optionID: underarm.id, name: "Underarm", minutes: 10,
                                                         priceAmount: 40))
    }

    @Test("Keep my day compact measures a service with options by its shortest option")
    func shortestOffer() {
        let services = [makeLaser(), Service(name: "Facial", durationMinutes: 30)]
        #expect(AvailabilitySettings.shortestOfferMinutes(of: services) == 10)
    }
}
