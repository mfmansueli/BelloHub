//
//  VisitDetailRowsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("VisitDetailRows")
struct VisitDetailRowsTests {
    private let formatters = Formatters(locale: Locale(identifier: "en_US"), timeZone: .gmt, currencyCode: "USD")

    private func rows(_ record: TreatmentRecord, entries: [RecordFieldEntry] = []) -> VisitDetailRows {
        VisitDetailRows(RecordCurrentValues(record: record, corrections: []), entries: entries, formatters: formatters)
    }

    private func makeRecord(result: RecordResult = .good) -> TreatmentRecord {
        TreatmentRecord(
            clientID: UUID(), serviceName: "Peel", createdAt: TestClock.now, result: result, notes: "Calm",
            technique: "Extraction", productsUsed: ["Niacinamide"], resultDetail: "Calmer skin",
            reaction: "Mild stinging", aftercare: "SPF 50"
        )
    }

    @Test("The answers come in the board's order, hers between the products and the private note")
    func order() {
        let area = RecordFieldEntry(key: "area", name: "Areas", kind: .text, value: "T zone")
        let found = rows(makeRecord(), entries: [area])
        #expect(found.done.map(\.id) == ["technique", "products", "field.area", "notes"])
        #expect(found.result.map(\.id) == ["result", "resultDetail", "reaction"])
        #expect(found.next.map(\.id) == ["aftercare"])
        #expect(found.done.filter(\.isPrivate).map(\.id) == ["notes"])
    }

    @Test("A reaction takes the attention color; a result she never chose is no row")
    func result() {
        #expect(rows(makeRecord(result: .reaction)).result.first?.isAttention == true)
        #expect(rows(makeRecord()).result.first?.isAttention == false)
        #expect(rows(makeRecord(result: .notRecorded)).result.map(\.id) == ["resultDetail", "reaction"])
    }

    @Test("A record with nothing written has no rows, and the products keep the key their corrections use")
    func empty() {
        let blank = TreatmentRecord(
            clientID: UUID(), serviceName: "Peel", createdAt: TestClock.now, result: .notRecorded
        )
        #expect(rows(blank).isEmpty)
        #expect(rows(makeRecord()).done[1].fieldKey == RecordCorrectableField.productsUsed.rawValue)
    }
}
