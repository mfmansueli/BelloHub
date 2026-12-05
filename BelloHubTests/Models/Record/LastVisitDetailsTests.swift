//
//  LastVisitDetailsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("LastVisitDetails")
struct LastVisitDetailsTests {
    private let locale = Locale(identifier: "en")

    private func makeRecord(
        technique: String? = nil, products: [String] = [], result: RecordResult = .neutral, detail: String? = nil,
        reaction: String? = nil
    ) -> TreatmentRecord {
        TreatmentRecord(
            clientID: UUID(), serviceName: "Glow", createdAt: TestClock.days(-30), result: result,
            technique: technique, productsUsed: products, resultDetail: detail, reaction: reaction
        )
    }

    private func rows(_ record: TreatmentRecord) -> [LastVisitDetails.Row] {
        LastVisitDetails.rows(for: record, locale: locale, list: { $0.joined(separator: ", ") })
    }

    @Test("Only what she wrote, in reading order: technique, products, result, reaction")
    func order() {
        let found = rows(makeRecord(
            technique: "Light pressure", products: ["Serum", "Mask"], result: .good, detail: "Even tone",
            reaction: "Mild redness"
        ))
        #expect(found.map(\.value) == [
            "Light pressure", "Serum, Mask", "\(RecordResult.good.title.resolved(in: locale)) · Even tone",
            "Mild redness"
        ])
        #expect(found.first?.label == RecordCorrectableField.technique.title.resolved(in: locale))
    }

    @Test("Blank fields give no row; a result she did not choose shows only her own words")
    func blanksAndNoChoice() {
        #expect(rows(makeRecord(technique: "  ", reaction: "")).isEmpty)
        #expect(rows(makeRecord(result: .notRecorded)).isEmpty)
        #expect(rows(makeRecord(result: .neutral, detail: "Calm")).map(\.value) == ["Calm"])
    }

    @Test("The card shows three lines at most, and never the service again")
    func cardLines() {
        let record = makeRecord(
            technique: "Glow", products: ["Serum", "Mask"], result: .good, reaction: "Mild redness"
        )
        let found = lines(record)
        #expect(found.count == 3)
        #expect(found.first == "Serum, Mask")
        #expect(found.last?.contains(RecordCorrectableField.reaction.title.resolved(in: locale)) == true)
        #expect(lines(makeRecord(technique: "Light pressure")) == ["Light pressure"])
        #expect(lines(makeRecord()).isEmpty)
        #expect(lines(makeRecord(), summary: "Calm skin") == ["Calm skin"])
    }

    private func lines(_ record: TreatmentRecord, summary: String? = nil) -> [String] {
        let visit = VisitSummary(
            record: record, visitDate: .resolve(record, appointmentStart: nil), photos: [], incidents: [],
            state: .locked, summary: summary
        )
        return LastVisitDetails.lines(for: visit, locale: locale, list: { $0.joined(separator: ", ") })
    }
}
