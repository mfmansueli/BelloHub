//
//  WorkplaceModeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Where she sees clients (D115): wire values from the contract, nil reads as studio, old setups still decode.
@Suite("WorkplaceMode")
struct WorkplaceModeTests {
    @Test("The raw values are the contract's wire values")
    func wire() {
        #expect(WorkplaceMode.allCases.map(\.rawValue) == ["studio", "clientHomes", "both"])
    }

    @Test("Never chosen reads as studio; an unknown stored value too")
    func fallback() throws {
        #expect(WorkplaceMode.resolved(nil) == .studio)
        let decoded = try JSONDecoder().decode([WorkplaceMode].self, from: Data(#"["boat"]"#.utf8))
        #expect(decoded == [.studio])
    }

    @Test("A place for studio and both; home visits for clientHomes and both")
    func rules() {
        #expect(WorkplaceMode.studio.hasPlace && !WorkplaceMode.studio.visitsHomes)
        #expect(!WorkplaceMode.clientHomes.hasPlace && WorkplaceMode.clientHomes.visitsHomes)
        #expect(WorkplaceMode.both.hasPlace && WorkplaceMode.both.visitsHomes)
    }

    @Test("A setup stored before D115 decodes with no mode and no area")
    func oldSetup() throws {
        var old = BookingSetup.starter(now: TestClock.now)
        old.workplaceMode = .both
        old.serviceArea = "Centro"
        var json = try JSONSerialization.jsonObject(with: JSONEncoder().encode(old)) as? [String: Any] ?? [:]
        json.removeValue(forKey: "workplaceMode")
        json.removeValue(forKey: "serviceArea")
        let decoded = try JSONDecoder().decode(BookingSetup.self, from: JSONSerialization.data(withJSONObject: json))
        #expect(decoded.workplaceMode == nil)
        #expect(decoded.serviceArea == nil)
        #expect(decoded.resolvedWorkplaceMode == .studio)
    }
}
