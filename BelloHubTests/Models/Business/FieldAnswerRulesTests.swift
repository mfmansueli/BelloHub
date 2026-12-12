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
    private func makeTemplate() -> RecordTemplate {
        RecordTemplate(fields: [
            RecordFieldSetting(profession: .esthetician, key: "est.skin", isOn: true)
        ], updatedAt: TestClock.now)
    }

    @Test("A written catalog field offers the profession's answers until she changes one")
    func catalogAnswersUntilChanged() throws {
        let catalogField = try #require(makeTemplate().fields.first { $0.key == "est.skin" })
        #expect(FieldAnswerRules.active(catalogField, catalogTags: ["Dry"]) == ["Dry"])
    }
}
