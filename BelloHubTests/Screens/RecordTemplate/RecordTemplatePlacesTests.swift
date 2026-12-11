//
//  RecordTemplatePlacesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// "Ficha e atendimento" (D130): client fields, the one editor's saving of every switch at once, catalog fields edited
/// through the editor, and moving fields within the list the screen shows.
@Suite("RecordTemplateEditor places")
struct RecordTemplatePlacesTests {
    private typealias Fixtures = RecordTemplateFixtures

    private var clientScope: RecordTemplateEditor.Scope {
        var scope = Fixtures.scope
        scope.place = .client
        return scope
    }

    @Test("A client field is added as hers, on the record, with its Importante saber mark and no visit switches")
    func addsClientField() throws {
        var draft = Fixtures.draft("Skin type", kind: .choice, options: "Dry\nOily")
        draft.showsInImportant = true
        draft.isRequired = true
        let id = UUID()
        let updated = try RecordTemplateEditor.adding(
            draft, to: Fixtures.makeTemplate(), scope: clientScope, makeID: { id }, now: Fixtures.later
        ).get()

        let field = try #require(updated.clientFields(for: .esthetician).first)
        #expect(field.place == .client && field.isCustom && field.isOn)
        #expect(field.showsInImportant)
        #expect(!field.isRequired)
        #expect(field.options == ["Dry", "Oily"])
        #expect(!updated.fields(for: .esthetician).contains { $0.key == field.key })
    }

    @Test("A client field can be switched off and on in its editor: it keeps its options and its place (8G, 8I)")
    func switchesAClientFieldOff() throws {
        let id = UUID()
        let template = try RecordTemplateEditor.adding(
            Fixtures.draft("Skin type", kind: .choice, options: "Dry\nOily"), to: Fixtures.makeTemplate(),
            scope: clientScope, makeID: { id }, now: Fixtures.later
        ).get()
        let field = try #require(template.clientFields(for: .esthetician).first)
        var draft = RecordFieldDraft(editing: field)
        draft.isOn = false
        let off = try RecordTemplateEditor.updating(
            field.key, with: draft, in: template, scope: clientScope, now: Fixtures.later
        ).get()
        let switched = try #require(off.clientFields(for: .esthetician).first)
        #expect(!switched.isOn && switched.options == field.options && switched.place == .client)
        draft.isOn = true
        let on = try RecordTemplateEditor.updating(
            field.key, with: draft, in: off, scope: clientScope, now: Fixtures.later
        ).get()
        #expect(on.clientFields(for: .esthetician) == [field])
    }

    @Test("A visit field saves its answers, Necessário, Em uso and services together")
    func addsVisitFieldWithSwitches() throws {
        var draft = Fixtures.draft("Products", kind: .text, options: "Serum\nMask")
        draft.isRequired = true
        draft.isOn = false
        let service = UUID()
        draft.serviceIDs = [service, service]
        let updated = try Fixtures.adding(draft, to: Fixtures.makeTemplate())
        let field = try #require(updated.fields.last { $0.profession == .esthetician && $0.isCustom })
        #expect(field.place == .visit)
        #expect(field.options == ["Serum", "Mask"])
        #expect(field.isRequired && !field.isOn)
        #expect(field.serviceIDs == [service])
    }

    @Test("A catalog field keeps its name and kind; its answers, switches and services change through the editor")
    func updatesCatalogField() throws {
        let template = Fixtures.makeTemplate()
        var draft = RecordFieldDraft(editing: try #require(template.fields.first), answers: ["Dry", "Oily"])
        draft.name = "Renamed"
        draft.isRequired = true
        draft.answers = ["Dry", "Oily", "Mixed"]
        let updated = try RecordTemplateEditor.updating(
            "est.skin", with: draft, in: template, scope: Fixtures.scope, now: Fixtures.later,
            catalogTags: ["Dry", "Oily"]
        ).get()
        let field = try #require(updated.fields.first)
        #expect(field.customName == nil)
        #expect(field.isRequired)
        #expect(field.options == ["Dry", "Oily", "Mixed"] && field.replacesCatalogAnswers)
    }

    @Test("Keeping the profession's answers leaves a catalog field on them")
    func catalogAnswersKept() throws {
        let template = Fixtures.makeTemplate()
        var draft = RecordFieldDraft(editing: try #require(template.fields.first), answers: ["Dry", "Oily"])
        draft.isRequired = true
        let updated = try RecordTemplateEditor.updating(
            "est.skin", with: draft, in: template, scope: Fixtures.scope, now: Fixtures.later,
            catalogTags: ["Dry", "Oily"]
        ).get()
        #expect(updated.fields.first?.options.isEmpty == true)
        #expect(updated.fields.first?.replacesCatalogAnswers == false)
    }

    @Test("The limit of thirty counts each place on its own")
    func limitPerPlace() {
        let full = Fixtures.full(custom: RecordTemplateEditor.maximumCustomFields)
        let draft = Fixtures.draft("New")
        #expect(RecordTemplateEditor.issue(in: draft, template: full, scope: Fixtures.scope) == .limitReached)
        #expect(RecordTemplateEditor.issue(in: draft, template: full, scope: clientScope) == nil)
    }

    @Test("A client field may not repeat the name of a visit field")
    func namesAcrossPlaces() {
        let template = Fixtures.makeTemplate(custom: [Fixtures.custom("Mood", key: "custom-mood")])
        let issue = RecordTemplateEditor.issue(in: Fixtures.draft("mood"), template: template, scope: clientScope)
        #expect(issue == .nameTaken)
    }

    @Test("Moving within the fields in use reorders them for the visit form and leaves the others in place")
    func movesWithinList() {
        let template = Fixtures.makeTemplate(custom: [
            Fixtures.custom("A", key: "custom-a"), Fixtures.custom("B", key: "custom-b")
        ])
        let inUse = template.visitFields(for: .esthetician).filter(\.isOn)
        #expect(inUse.map(\.key) == ["est.skin", "custom-a", "custom-b"])
        let moved = RecordTemplateEditor.movingFields(
            inUse.map(\.id), from: IndexSet(integer: 2), to: 0, in: template, now: Fixtures.later
        )
        #expect(moved.fields.map(\.key) == ["custom-b", "est.technique", "est.skin", "custom-a", "hair.formula"])
        #expect(moved.updatedAt == Fixtures.later)
    }

    @Test("The row's details: kind, answers, needed, hers and the services, or Importante saber for a client field")
    func details() {
        let visit = RecordFieldSetting(
            profession: .esthetician, key: "custom-p", customName: "P", isOn: true, kind: .multiChoice,
            options: ["a", "b"], isRequired: true
        )
        #expect(FieldDetail.parts(of: visit, answerCount: 2, services: "Peel") == [
            .kind(.multiChoice), .suggestions(2), .required, .mine, .onlyFor("Peel")
        ])
        let client = RecordFieldSetting(
            profession: .esthetician, key: "custom-c", customName: "C", isOn: true, isRequired: true, place: .client,
            showsInImportant: true
        )
        #expect(FieldDetail.parts(of: client, answerCount: 0, services: "Peel") == [.kind(.text), .important, .mine])
        let number = RecordFieldSetting(profession: .esthetician, key: "est.n", isOn: true, kind: .number)
        #expect(FieldDetail.parts(of: number, answerCount: 3, services: nil) == [.kind(.number)])
    }

    @Test("The app's own things say their suggestions, or none yet, and that allergies always show in Important")
    func builtInDetails() {
        #expect(
            FieldDetail.parts(of: .allergy, suggestionCount: 3) == [.kind(.text), .suggestions(3), .alwaysImportant]
        )
        #expect(FieldDetail.parts(of: .recurringRequest, suggestionCount: 0) == [.kind(.text), .noSuggestions])
        #expect(FieldDetail.parts(of: .nextSession, suggestionCount: 0) == [.dateRange])
        let off = RecordFieldSetting(profession: .esthetician, key: "custom-x", customName: "X", isOn: false)
        #expect(FieldDetail.parts(of: off, answerCount: 2, services: nil) == [.off, .mine])
    }

    @Test("A new visit field starts as one option with two answers to fill; a client field as free text")
    func newDrafts() {
        #expect(RecordFieldDraft(newIn: .visit).kind == .choice)
        #expect(RecordFieldDraft(newIn: .visit).answers == ["", ""])
        #expect(RecordFieldDraft(newIn: .client).kind == .text)
        var draft = RecordFieldDraft(newIn: .client)
        draft.choose(.multiChoice)
        #expect(draft.answers == ["", ""])
    }
}
