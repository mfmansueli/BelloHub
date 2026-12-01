//
//  FieldAnswerRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The answers of one field as "Respostas salvas" changes them (D130): records are never touched, a choice keeps two
/// answers, a written catalog field moves from the profession's answers to hers on the first change.
@Suite("FieldAnswerRules")
struct FieldAnswerRulesTests {
    private let now = TestClock.days(1)

    private func makeTemplate() -> RecordTemplate {
        RecordTemplate(fields: [
            RecordFieldSetting(profession: .esthetician, key: "est.skin", isOn: true),
            RecordFieldSetting(
                profession: .esthetician, key: "custom-feel", customName: "Feeling", isOn: true, kind: .choice,
                options: ["Calm", "Tense", "Ticklish"]
            ),
            RecordFieldSetting(
                profession: .esthetician, key: "custom-num", customName: "Depth", isOn: true, kind: .number
            )
        ], intake: [], updatedAt: TestClock.now)
    }

    private let skin = FieldAnswerRules.Target(
        profession: .esthetician, key: "est.skin", catalogTags: ["Dry", "Oily"]
    )
    private let feel = FieldAnswerRules.Target(profession: .esthetician, key: "custom-feel")

    private func field(_ key: String, in template: RecordTemplate) -> RecordFieldSetting? {
        template.fields.first { $0.key == key }
    }

    @Test("A written catalog field offers the profession's answers until she changes one")
    func catalogAnswersUntilChanged() throws {
        let template = makeTemplate()
        let catalogField = try #require(field("est.skin", in: template))
        #expect(FieldAnswerRules.active(catalogField, catalogTags: ["Dry"]) == ["Dry"])

        let updated = try FieldAnswerRules.adding("Mixed", to: skin, in: template, now: now).get()
        let changed = try #require(field("est.skin", in: updated))
        #expect(changed.options == ["Dry", "Oily", "Mixed"])
        #expect(changed.replacesCatalogAnswers)
        #expect(updated.updatedAt == now)
    }

    @Test("A repeated answer is refused, naming the one she already has, ignoring case and accents")
    func duplicateRefused() {
        let result = FieldAnswerRules.adding("calm", to: feel, in: makeTemplate(), now: now)
        #expect(result == .failure(.duplicate("Calm")))
    }

    @Test("Renaming keeps the place and refuses a name another answer has")
    func renaming() throws {
        let template = makeTemplate()
        let renamed = try FieldAnswerRules.renaming("Tense", to: "Tight", of: feel, in: template, now: now).get()
        #expect(field("custom-feel", in: renamed)?.options == ["Calm", "Tight", "Ticklish"])
        let taken = FieldAnswerRules.renaming("Tense", to: "CALM", of: feel, in: template, now: now)
        #expect(taken == .failure(.duplicate("Calm")))
    }

    @Test("Archiving moves an answer under Arquivadas and restoring puts it back at the end")
    func archiveAndRestore() throws {
        let archived = try FieldAnswerRules.archiving("Calm", of: feel, in: makeTemplate(), now: now).get()
        #expect(field("custom-feel", in: archived)?.options == ["Tense", "Ticklish"])
        #expect(field("custom-feel", in: archived)?.archivedOptions == ["Calm"])

        let restored = try FieldAnswerRules.restoring("Calm", of: feel, in: archived, now: now).get()
        #expect(field("custom-feel", in: restored)?.options == ["Tense", "Ticklish", "Calm"])
        #expect(field("custom-feel", in: restored)?.archivedOptions.isEmpty == true)
    }

    @Test("A choice field keeps at least two answers")
    func choiceKeepsTwo() throws {
        let once = try FieldAnswerRules.deleting("Calm", of: feel, in: makeTemplate(), now: now).get()
        #expect(FieldAnswerRules.deleting("Tense", of: feel, in: once, now: now) == .failure(.tooFew))
        #expect(FieldAnswerRules.archiving("Tense", of: feel, in: once, now: now) == .failure(.tooFew))
    }

    @Test("Deleting an archived answer only removes it from Arquivadas")
    func deleteArchived() throws {
        let archived = try FieldAnswerRules.archiving("Calm", of: feel, in: makeTemplate(), now: now).get()
        let deleted = try FieldAnswerRules.deleting("Calm", of: feel, in: archived, now: now).get()
        #expect(field("custom-feel", in: deleted)?.archivedOptions.isEmpty == true)
        #expect(field("custom-feel", in: deleted)?.options == ["Tense", "Ticklish"])
    }

    @Test("Reordering follows onMove")
    func moving() throws {
        let moved = try FieldAnswerRules.moving(
            in: feel, from: IndexSet(integer: 2), to: 0, template: makeTemplate(), now: now
        ).get()
        #expect(field("custom-feel", in: moved)?.options == ["Ticklish", "Calm", "Tense"])
    }

    @Test("A number field has no answers and a missing field is not found")
    func noAnswers() {
        let number = FieldAnswerRules.Target(profession: .esthetician, key: "custom-num")
        #expect(FieldAnswerRules.adding("5", to: number, in: makeTemplate(), now: now) == .failure(.notFound))
        let gone = FieldAnswerRules.Target(profession: .esthetician, key: "custom-gone")
        #expect(FieldAnswerRules.adding("x", to: gone, in: makeTemplate(), now: now) == .failure(.notFound))
    }

    @Test("A choice field stops at twelve answers")
    func choiceLimit() {
        let options = (1...12).map { "Option \($0)" }
        let template = RecordTemplate(fields: [
            RecordFieldSetting(
                profession: .esthetician, key: "custom-feel", customName: "Feeling", isOn: true, kind: .choice,
                options: options
            )
        ], intake: [], updatedAt: TestClock.now)
        #expect(FieldAnswerRules.adding("Option 13", to: feel, in: template, now: now) == .failure(.tooMany))
    }
}
