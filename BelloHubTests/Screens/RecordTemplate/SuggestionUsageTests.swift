//
//  SuggestionUsageTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// "Used on N records" counts whole items only, from where each thing is written.
@Suite("SuggestionUsage")
struct SuggestionUsageTests {
    @Test("A client's allergy counts once per client, as a whole item, ignoring case")
    func allergies() {
        var ana = makeClient()
        ana.allergies = ["Latex", "nickel"]
        var bia = makeClient(name: "Bia")
        bia.allergies = ["Nickel 10%"]
        let counts = SuggestionUsage.counts(
            of: ["Nickel", "Latex", "Ice"], in: .builtIn(.allergy), records: [], clients: [ana, bia]
        )
        #expect(counts == ["Nickel": 1, "Latex": 1, "Ice": 0])
    }

    @Test("The visit's products field reads the record's products; aftercare reads the written aftercare")
    func visitFields() {
        var record = TreatmentRecord(clientID: UUID(), serviceName: "Peel", createdAt: TestClock.now)
        record.productsUsed = ["Retinol", "SPF"]
        record.aftercare = "Ice, SPF 50 daily"
        let products = SuggestionUsage.counts(
            of: ["Retinol"], in: .field(key: "esthetician.products", place: .visit), records: [record], clients: []
        )
        #expect(products == ["Retinol": 1])
        let aftercare = SuggestionUsage.counts(
            of: ["SPF 50 daily", "Ice"], in: .builtIn(.aftercare), records: [record], clients: []
        )
        #expect(aftercare == ["SPF 50 daily": 1, "Ice": 1])
    }
}
