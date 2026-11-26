//
//  RecordFieldAnswersTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

private typealias Fixtures = RecordTemplateFixtures

/// SET-23: the profession's quick answers of a written field can be trimmed, down to none, and put back.
@Suite("Record field quick answers")
struct RecordFieldAnswersTests {
    private let catalog = ["Oily", "Dry", "Rosacea"]

    @Test("A written field offers the profession's answers until she changes them, then hers, even none")
    func quickAnswersRule() {
        var field = RecordFieldSetting(profession: .esthetician, key: "est.skin", isOn: true)
        #expect(field.quickAnswers(catalogTags: catalog) == catalog)
        field.options = ["Oily"]
        #expect(field.quickAnswers(catalogTags: catalog) == ["Oily"])
        field.options = []
        field.replacesCatalogAnswers = true
        #expect(field.quickAnswers(catalogTags: catalog).isEmpty)
        field.kind = .number
        field.replacesCatalogAnswers = false
        #expect(field.quickAnswers(catalogTags: catalog).isEmpty, "a number is typed, never chips")
    }

    @Test("Removing answers keeps the rest in her order; removing all keeps none; restoring brings the catalog back")
    func trimAndRestore() {
        let template = Fixtures.makeTemplate()
        let trimmed = RecordTemplateEditor.settingAnswers(
            "est.skin", answers: ["Rosacea", " Oily ", "oily", ""], for: .esthetician, in: template, now: Fixtures.later
        )
        let skin = trimmed.fields.first { $0.key == "est.skin" }
        #expect(skin?.options == ["Rosacea", "Oily"])
        #expect(skin?.replacesCatalogAnswers == true)
        #expect(trimmed.updatedAt == Fixtures.later)

        let none = RecordTemplateEditor.settingAnswers(
            "est.skin", answers: [], for: .esthetician, in: trimmed, now: Fixtures.later
        )
        #expect(none.fields.first { $0.key == "est.skin" }?.quickAnswers(catalogTags: catalog) == [])

        let restored = RecordTemplateEditor.restoringAnswers(
            "est.skin", for: .esthetician, in: none, now: Fixtures.later
        )
        #expect(restored.fields.first { $0.key == "est.skin" }?.quickAnswers(catalogTags: catalog) == catalog)
    }

    @Test("A template saved before the flag existed reads as the profession's answers")
    func oldTemplateDecodes() throws {
        let json = #"{"profession":"esthetician","key":"est.skin","isOn":true}"#
        let field = try JSONDecoder().decode(RecordFieldSetting.self, from: Data(json.utf8))
        #expect(!field.replacesCatalogAnswers)
        #expect(field.quickAnswers(catalogTags: catalog) == catalog)
    }
}
