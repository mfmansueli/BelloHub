//
//  FormTemplateLibraryTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormTemplateLibrary")
struct FormTemplateLibraryTests {
    private let structure = Data("""
    {"templates": [
      {"key": "skin", "professions": ["esthetician"], "scoresPoints": true,
       "indicators": [{"key": "total", "starts": [0, 4, 8]}],
       "questions": [
         {"key": "feel", "kind": "single", "required": true,
          "options": [{"key": "fine"}, {"key": "tight", "values": {"total": 2}}]},
         {"key": "wet", "kind": "yesNo", "options": [{"key": "yes", "values": {"total": 1}}]},
         {"key": "slider", "kind": "slider"},
         {"key": "notes", "kind": "text", "required": false}]},
      {"key": "feedback", "questions": [{"key": "how", "kind": "text"}]},
      {"key": "hair", "professions": ["hair"], "questions": [{"key": "wash", "kind": "number"}]},
      {"key": "untranslated", "questions": [{"key": "q", "kind": "text"}]}
    ]}
    """.utf8)

    private let words = Data("""
    {"localization": "en", "rangeNames": ["Low score", "Medium score", "High score"],
     "templates": {
      "skin": {"title": "Skin", "details": "Two minutes.", "indicators": {"total": "Total"},
               "questions": {"feel": {"text": "How?", "options": {"fine": "Fine", "tight": "Tight"}},
                             "wet": {"text": "Wet?"}, "slider": {"text": "?"}, "notes": {"text": "More?"}}},
      "feedback": {"title": "Feedback", "questions": {"how": {"text": "How was it?"}}},
      "hair": {"title": "Hair", "questions": {"wash": {"text": "How many times?"}}}
     }}
    """.utf8)

    private func library() throws -> FormTemplateLibrary {
        try FormTemplateLibrary.decode(structure: structure, words: words)
    }

    @Test("A template brings questions, answers and values; ranges have neutral names and empty texts (D122)")
    func template() throws {
        let skin = try #require(try library().template("skin"))
        #expect(skin.professions == [.esthetician])
        #expect(skin.form.title == "Skin")
        #expect(skin.form.scoresPoints)
        let indicator = try #require(skin.form.indicators.first)
        #expect(indicator.name == "Total")
        #expect(indicator.ranges.map(\.start) == [0, 4, 8])
        #expect(indicator.ranges.map(\.name) == ["Low score", "Medium score", "High score"])
        #expect(indicator.ranges.allSatisfy { $0.note.isEmpty })
        #expect(skin.form.questions.map(\.kind) == [.singleChoice, .yesNo, .text])
        #expect(skin.form.questions[0].options.map(\.text) == ["Fine", "Tight"])
        #expect(skin.form.questions[0].options[1].points(for: indicator.id) == 2)
        #expect(skin.form.questions[1].options.map(\.id) == [FormOption.yesID, FormOption.noID])
        #expect(skin.form.questions[1].options[0].points(for: indicator.id) == 1)
        #expect(skin.form.questions[2].isRequired == false)
        #expect(CustomFormRules.saveIssues(skin.form).isEmpty)
    }

    @Test("Her professions' templates come first, then the ones for everyone; none yet gets what Other gets")
    func offered() throws {
        let library = try library()
        #expect(library.templates(for: [.esthetician]).map(\.key) == ["skin", "feedback"])
        #expect(library.templates(for: [.hair, .esthetician]).map(\.key) == ["skin", "hair", "feedback"])
        #expect(library.templates(for: []).map(\.key) == ["feedback"])
    }

    @Test("A template with no words in the language is left out")
    func missingWords() throws {
        #expect(try library().template("untranslated") == nil)
    }

    @Test("Using a template makes a draft of her own that scores like the template")
    func use() throws {
        let skin = try #require(try library().template("skin"))
        let copy = CustomFormRules.copy(of: skin.form, templateKey: skin.key, now: formsNow)
        #expect(copy.templateKey == "skin")
        #expect(copy.indicators.first?.ranges.map(\.name) == ["Low score", "Medium score", "High score"])
        let answer = FormAnswer(questionID: copy.questions[0].id, value: .choices([copy.questions[0].options[1].id]))
        #expect(FormScoring.score(copy, answers: [answer]).indicators.first?.points == 2)
    }

    @Test("Broken files fail to load")
    func malformed() {
        #expect(throws: FormTemplateLibrary.LoadError.malformed) {
            try FormTemplateLibrary.decode(structure: Data("{".utf8), words: words)
        }
    }

    @Test("Every bundled language loads, with the same templates, and each template can be saved as is",
          arguments: AppLocalization.allCases)
    func bundled(localization: AppLocalization) throws {
        let english = try BundleFormTemplateLibraryProvider().library(for: .en)
        let library = try BundleFormTemplateLibraryProvider().library(for: localization)
        #expect(library.templates.map(\.key) == english.templates.map(\.key))
        for template in library.templates {
            #expect(CustomFormRules.saveIssues(template.form).isEmpty, "\(template.key) in \(localization)")
            #expect(template.form.questions.count == english.template(template.key)?.form.questions.count)
        }
    }
}
