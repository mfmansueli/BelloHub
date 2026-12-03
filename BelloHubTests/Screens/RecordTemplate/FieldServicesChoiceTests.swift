//
//  FieldServicesChoiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FieldServicesChoice")
struct FieldServicesChoiceTests {
    private let ids = (0..<3).map { _ in UUID() }

    @Test("Nothing chosen means every service, and every service on is kept as nothing chosen")
    func everyService() {
        var choice = FieldServicesChoice(services: ids, selected: [])
        #expect(choice.isEvery && choice.stored.isEmpty)
        choice.set(ids[1], on: false)
        #expect(!choice.isEvery && choice.stored == [ids[0], ids[2]])
        choice.set(ids[1], on: true)
        #expect(choice.stored.isEmpty, "a service made later asks the field too")
    }

    @Test("Every service can be switched off and on at once, but none at all cannot be kept")
    func none() {
        var choice = FieldServicesChoice(services: ids, selected: [ids[2]])
        #expect(choice.stored == [ids[2]])
        choice.setEvery(false)
        #expect(!choice.isValid)
        choice.set(ids[0], on: true)
        #expect(choice.isValid && choice.stored == [ids[0]])
        choice.setEvery(true)
        #expect(choice.isEvery)
    }

    @Test("A deleted service no longer narrows the field")
    func deletedService() {
        #expect(FieldServicesChoice(services: ids, selected: [UUID()]).isEvery)
    }
}
