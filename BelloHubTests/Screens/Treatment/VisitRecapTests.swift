//
//  VisitRecapTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("VisitRecap")
struct VisitRecapTests {
    private let fields = [
        TreatmentFormField(key: "x.technique", name: "Technique", input: .text, role: .technique),
        TreatmentFormField(key: "notes", name: "Notes", input: .text, role: .notes),
        TreatmentFormField(key: "x.mask", name: "Mask", input: .yesNo, role: .generic)
    ]
    private let words = VisitRecap.Words(
        howItWent: "How did it go?", photos: "Photos", result: { $0.rawValue },
        answer: { value, field in field.input == .yesNo ? "Yes" : value }, count: { "\($0)" }
    )

    @Test("How it went, then what she filled in form order, then the photos; empty fields are left out")
    func rows() {
        let draft = TreatmentDraft(result: .good, values: ["notes": "Calm", "x.mask": RecordFieldEntry.yes])
        let rows = VisitRecap.rows(draft: draft, fields: fields, photoCount: 2, words: words)
        #expect(rows.map(\.id) == ["result", "notes", "x.mask", "photos"])
        #expect(rows.map(\.value) == ["good", "Calm", "Yes", "2"])
    }

    @Test("Nothing chosen and no photos: only her words")
    func onlyWords() {
        let draft = TreatmentDraft(result: .notRecorded, values: ["x.technique": "Light"])
        let rows = VisitRecap.rows(draft: draft, fields: fields, photoCount: 0, words: words)
        #expect(rows.map(\.label) == ["Technique"])
    }
}
