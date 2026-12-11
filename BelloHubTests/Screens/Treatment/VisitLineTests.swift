//
//  VisitLineTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("VisitLine")
struct VisitLineTests {
    private func makeField(
        _ key: String, _ role: TreatmentFormField.Role = .generic, input: TreatmentFormField.Input = .text
    ) -> TreatmentFormField {
        TreatmentFormField(key: key, name: key, input: input, role: role)
    }

    private func makeFields() -> [TreatmentFormField] {
        [
            makeField("skin", input: .choice(["Dry"])), makeField("technique", .technique), makeField("notes", .notes),
            makeField("reaction", .reaction), makeField("aftercare", .aftercare)
        ]
    }

    private func makeLine(
        _ draft: TreatmentDraft = TreatmentDraft(), missing: Set<String> = [], showsMore: Bool = false,
        saidNoReturn: Bool = false, fields: [TreatmentFormField]? = nil
    ) -> VisitLine {
        VisitLine.make(
            VisitFormSections.split(fields ?? makeFields(), draft: draft), draft: draft, missing: missing,
            showsMore: showsMore, saidNoReturn: saidNoReturn
        )
    }

    @Test("Her fields, the notes, how it went, the aftercare and the return, in this order")
    func order() {
        #expect(makeLine().entries.map(\.id) == [
            "skin", "technique", "notes", VisitLine.resultID, "aftercare", VisitLine.nextVisitID
        ])
        #expect(makeLine().total == 6)
    }

    @Test("Filled counts words, a result and a return; blank words are empty")
    func filled() {
        var draft = TreatmentDraft()
        draft.set("Dry", for: "skin")
        draft.set("  ", for: "notes")
        #expect(makeLine(draft).filled == 1)
        draft.result = .good
        draft.set("4 wk", for: TreatmentFormField.nextSessionKey)
        #expect(makeLine(draft).filled == 3)
    }

    @Test("No return visit fills the return, and no result recorded does not fill how it went")
    func answersWithoutWords() {
        var draft = TreatmentDraft()
        draft.result = .notRecorded
        #expect(makeLine(draft).filled == 0)
        #expect(makeLine(draft, saidNoReturn: true).filled == 1)
    }

    @Test("Next is the first empty field after the open one, and goes round to the top")
    func next() {
        var draft = TreatmentDraft()
        draft.set("Dry", for: "skin")
        #expect(makeLine(draft).next(after: nil)?.id == "technique")
        #expect(makeLine(draft).next(after: "technique")?.id == "notes")
        #expect(makeLine(draft).next(after: VisitLine.nextVisitID)?.id == "technique")
    }

    @Test("With only the open field empty there is no next one")
    func nothingNext() {
        var draft = TreatmentDraft()
        for key in ["skin", "technique", "notes", "aftercare", TreatmentFormField.nextSessionKey] {
            draft.set("x", for: key)
        }
        #expect(makeLine(draft).next(after: VisitLine.resultID) == nil)
        #expect(!makeLine(draft).isAllFilled)
        draft.result = .great
        #expect(makeLine(draft).isAllFilled)
        #expect(makeLine(draft).next(after: nil) == nil)
    }

    @Test("What is needed to finalize is marked")
    func missing() {
        #expect(makeLine(missing: ["technique"]).missing.map(\.id) == ["technique"])
        #expect(makeLine().missing.isEmpty)
    }

    @Test("The reaction is written inside how it went, and only after Reaction")
    func reaction() {
        #expect(makeLine().entryID(ofField: "reaction") == nil)
        var draft = TreatmentDraft()
        draft.result = .reaction
        #expect(makeLine(draft).entryID(ofField: "reaction") == VisitLine.resultID)
        #expect(makeLine(draft).total == makeLine().total)
    }

    @Test("Folded fields join the line only once she opens them")
    func folded() {
        let fields = ["a", "b", "c"].map { makeField($0) }
        #expect(!makeLine(fields: fields).entries.contains { $0.id == "c" })
        #expect(makeLine(showsMore: true, fields: fields).entries.contains { $0.id == "c" })
    }

    @Test("The writing page goes through the written fields only, with her own notes marked private")
    func writing() {
        var draft = TreatmentDraft()
        draft.result = .reaction
        let pages = VisitWriting.make(makeLine(draft), startingAt: "notes", returnName: "Come back in")
        #expect(pages.places.map(\.key) == ["technique", "notes", "reaction", "aftercare"])
        #expect(pages.previous?.key == "technique")
        #expect(pages.next?.key == "reaction")
        #expect(pages.places.filter(\.isPrivate).map(\.key) == ["notes"])
    }

    @Test("Her own words for the return are written last, only when she is writing them")
    func writingTheReturn() {
        let pages = VisitWriting.make(
            makeLine(), startingAt: TreatmentFormField.nextSessionKey, returnName: "Come back in"
        )
        #expect(pages.current?.name == "Come back in")
        #expect(pages.next == nil)
    }

    @Test("Come back in leaves the line when she switched it off (D336)")
    func returnSwitchedOff() {
        let draft = TreatmentDraft()
        let line = VisitLine.make(VisitFormSections.split(makeFields(), draft: draft), draft: draft, asksReturn: false)
        #expect(!line.entries.map(\.id).contains(VisitLine.nextVisitID))
    }
}
