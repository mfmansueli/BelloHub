//
//  ConsentServiceRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ConsentServiceRules (F6, D251)")
struct ConsentServiceRulesTests {
    @Test("The services that suggest the consent, by name, a switched-off one too; others are left out")
    func suggesting() {
        let consent = makeID(950)
        var off = Service(name: "Érbium laser", durationMinutes: 30, suggestedConsentID: consent)
        off.isActive = false
        let services = [
            Service(name: "peel", durationMinutes: 60, suggestedConsentID: consent),
            Service(name: "Cleansing", durationMinutes: 60, suggestedConsentID: makeID(951)),
            off,
            Service(name: "Brows", durationMinutes: 30)
        ]
        let found = ConsentServiceRules.suggesting(consent, in: services, locale: Locale(identifier: "en"))
        #expect(found.map(\.name) == ["Érbium laser", "peel"])
        #expect(ConsentServiceRules.suggesting(makeID(952), in: services, locale: Locale(identifier: "en")).isEmpty)
    }
}
