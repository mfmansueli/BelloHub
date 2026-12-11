//
//  ReviewMergeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ReviewMerge")
struct ReviewMergeTests {
    private let fields = [
        TreatmentFormField(key: "notes", name: "Observations", input: .text, role: .notes),
        TreatmentFormField(key: "x.technique", name: "Technique", input: .text, role: .technique),
        TreatmentFormField(key: "x.skin", name: "Skin", input: .choice(["Dry", "Oily"]), role: .generic),
        TreatmentFormField(key: "x.depth", name: "Depth", input: .number(unit: "mm"), role: .generic)
    ]

    private func proposals(_ values: [String: String]) -> ReviewMerge.Proposals {
        ReviewMerge.proposals(
            from: StructuredRecordDraft(values: values, summary: nil), fields: fields,
            locale: Locale(identifier: "en_US")
        )
    }

    @Test("One card per filled field, in the form's order; unknown keys and blanks make none")
    func cards() {
        let found = proposals(["x.technique": "Light", "notes": "Sensitive", "nope": "ignored", "x.skin": "  "])
        #expect(found.items.map(\.field.key) == ["notes", "x.technique"])
        #expect(found.rejectedCount == 0)
    }

    @Test("A number that is not one is turned away and counted; a choice she did not list is kept as new (MR-C16)")
    func invalidValuesAreRejected() {
        let found = proposals(["x.skin": "Combination", "x.depth": "deep", "notes": "ok"])
        #expect(found.items.map(\.field.key) == ["notes", "x.skin"])
        #expect(found.rejectedCount == 1)
        #expect(found.items[1].proposed == "Combination" && found.items[1].newWords == ["Combination"])
    }

    @Test("A choice is written the way her list writes it, and is not new")
    func knownChoiceIsNotNew() {
        let item = proposals(["x.skin": "dry"]).items[0]
        #expect(item.proposed == "Dry" && item.newWords.isEmpty)
    }

    @Test("A field that held something shows before → now; the same answer shows no before (CV-DT6)")
    func previousValue() {
        var current = TreatmentDraft()
        current.set("Oily", for: "x.skin")
        current.set("Light", for: "x.technique")
        let found = ReviewMerge.proposals(
            from: StructuredRecordDraft(values: ["x.skin": "Dry", "x.technique": "Light"], summary: nil),
            fields: fields, current: current, locale: Locale(identifier: "en_US")
        )
        #expect(found.items.first { $0.field.key == "x.skin" }?.previous == "Oily")
        #expect(found.items.first { $0.field.key == "x.technique" }?.previous == nil)
    }

    @Test("A product she never listed reads as new; one she has does not")
    func newProducts() {
        let productFields = [TreatmentFormField(key: "x.products", name: "Products", input: .products, role: .generic)]
        let found = ReviewMerge.proposals(
            from: StructuredRecordDraft(values: ["x.products": "Mandelic acid\nTranexamic acid"], summary: nil),
            fields: productFields, products: ["mandelic acid"], locale: Locale(identifier: "en_US")
        )
        #expect(found.items.first?.newWords == ["Tranexamic acid"])
    }

    @Test("Nothing used once every row is unchecked (CV-DT7)")
    func nothingUsed() {
        var items = proposals(["notes": "Sensitive", "x.technique": "Light"]).items
        #expect(!ReviewMerge.nothingUsed(items))
        items[0].decision = .dropped
        items[1].decision = .dropped
        #expect(ReviewMerge.nothingUsed(items))
    }

    @Test("Every card starts on Use (D129d)")
    func cardsStartOnUse() {
        let items = proposals(["notes": "Sensitive", "x.technique": "Light"]).items
        #expect(items.allSatisfy { $0.decision == .accepted })
        #expect(ReviewMerge.isComplete(items))
    }

    @Test("Nothing reaches the draft while a card is pending, dropped or empty; an edit wins over the proposal")
    func applyOnlyWhatShesDecided() {
        var items = proposals(["notes": "Sensitive", "x.technique": "Light"]).items
        items[0].decision = .pending
        items[1].decision = .pending
        #expect(!ReviewMerge.isComplete(items))
        #expect(ReviewMerge.apply(items, to: TreatmentDraft()).isEmpty)
        items[0].decision = .edited("Very sensitive")
        items[1].decision = .dropped
        let draft = ReviewMerge.apply(items, to: TreatmentDraft())
        #expect(draft.value(for: "notes") == "Very sensitive")
        #expect(draft.value(for: "x.technique").isEmpty)
    }

    @Test("aiAssisted is true only after a finished review that kept something")
    func aiAssistedGate() {
        var items = proposals(["notes": "Sensitive", "x.technique": "Light"]).items
        items[0].decision = .pending
        items[1].decision = .pending
        #expect(!ReviewMerge.isAIAssisted(items), "pending")
        items[0].decision = .accepted
        #expect(!ReviewMerge.isAIAssisted(items), "one still pending")
        items[1].decision = .dropped
        #expect(ReviewMerge.isAIAssisted(items))
        items[0].decision = .dropped
        #expect(!ReviewMerge.isAIAssisted(items), "everything dropped: she wrote nothing with the AI")
    }

    @Test("A reaction she uses marks the visit as one only when no result was chosen")
    func reactionSetsTheResult() {
        let reactionField = TreatmentFormField(key: "x.reaction", name: "Reaction", input: .text, role: .reaction)
        let withReaction = fields + [reactionField]
        var items = ReviewMerge.proposals(
            from: StructuredRecordDraft(values: ["x.reaction": "Redness", "notes": "ok"], summary: nil),
            fields: withReaction, locale: Locale(identifier: "en_US")
        ).items
        #expect(ReviewMerge.result(after: items, current: nil) == .reaction)
        #expect(ReviewMerge.result(after: items, current: .good) == .good, "her own choice stays")
        items[1].decision = .dropped
        #expect(items[1].field.role == .reaction)
        #expect(ReviewMerge.result(after: items, current: nil) == nil, "a reaction she did not use changes nothing")
    }

    @Test("The fields the AI left empty are listed as not mentioned")
    func notMentioned() {
        let items = proposals(["notes": "Sensitive"]).items
        #expect(ReviewMerge.notMentioned(items, fields: fields).map(\.key) == ["x.technique", "x.skin", "x.depth"])
    }
}
