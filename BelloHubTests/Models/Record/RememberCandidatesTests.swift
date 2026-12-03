//
//  RememberCandidatesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("RememberCandidates")
struct RememberCandidatesTests {
    private let locale = Locale(identifier: "en")
    private let client = Client(name: "Ana Costa", createdAt: TestClock.now)

    private func makeRecord(
        reaction: String? = nil, detail: String? = nil, products: [String] = [], custom: [RecordFieldEntry] = []
    ) -> TreatmentRecord {
        TreatmentRecord(
            clientID: client.id, serviceName: "Peel", createdAt: TestClock.days(-1), productsUsed: products,
            resultDetail: detail, reaction: reaction, fieldEntries: custom
        )
    }

    private func found(_ record: TreatmentRecord, about client: Client? = nil) -> [RememberCandidate] {
        RememberCandidates.make(
            values: RecordCurrentValues(record: record, corrections: []), client: client ?? self.client,
            locale: locale, answer: { $0.value }
        )
    }

    @Test("Nothing written that day, nothing offered")
    func nothing() {
        #expect(found(makeRecord()).isEmpty)
    }

    @Test("The reaction and the result first, then each product, then her own fields")
    func order() {
        let field = RecordFieldEntry(key: "custom.skin", name: "Skin", kind: .text, value: "Calm")
        let candidates = found(makeRecord(
            reaction: "Mild stinging", detail: "Even tone", products: ["Lactic acid", "Serum"], custom: [field]
        ))
        #expect(candidates.map(\.value) == ["Mild stinging", "Even tone", "Lactic acid", "Serum", "Calm"])
        #expect(candidates.last?.line == "Skin: Calm")
    }

    @Test("A line keeps the field's name, and a number's chip has it too")
    func labels() {
        let number = RecordFieldEntry(key: "custom.ph", name: "pH", kind: .number, value: "5.5")
        let candidates = found(makeRecord(custom: [number]))
        #expect(candidates.map(\.value) == ["pH: 5.5"])
        #expect(candidates.map(\.line) == ["pH: 5.5"])
    }

    @Test("What About already says, in any list, is never offered, whatever its case")
    func knownIsNotOffered() {
        var known = client
        known.sensitivities = ["mild STINGING"]
        known.fieldEntries = [RecordFieldEntry(key: "custom.skin", name: "Skin", kind: .text, value: "Calm")]
        known.rememberedLines = [RememberedLine(text: "Products used: Serum", since: TestClock.now, recordID: nil)]
        let field = RecordFieldEntry(key: "custom.other", name: "Mood", kind: .text, value: "calm")
        #expect(found(makeRecord(reaction: "Mild stinging", custom: [field]), about: known).isEmpty)
    }

    @Test("A long answer or one of several lines is a note of that day, not an option")
    func longAnswers() {
        let long = String(repeating: "a", count: RememberCandidates.maxLength + 1)
        #expect(found(makeRecord(reaction: long, detail: "One\nTwo")).isEmpty)
    }

    @Test("At most eight options")
    func limit() {
        let products = (1...12).map { "Product \($0)" }
        #expect(found(makeRecord(products: products)).count == RememberCandidates.maxCount)
    }
}
