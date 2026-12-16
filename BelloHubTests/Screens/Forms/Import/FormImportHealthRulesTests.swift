//
//  FormImportHealthRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Importing a paper health form into the health form (canvas 12.1): the lines that ask a question the health form
/// has switch it on, in five languages; the rest become her own questions; name, date and signature stay out.
@Suite("FormImportHealthRules")
struct FormImportHealthRulesTests {
    private func catalog(_ localization: AppLocalization) throws -> HealthFormCatalog {
        try BundleHealthFormCatalogProvider().catalog(for: localization)
    }

    @Test("A line matches the health form question it asks", arguments: [
        (AppLocalization.ptBR, "Tem alguma alergia?", "allergies"),
        (AppLocalization.ptBR, "Toma algum remédio?", "medication"),
        (AppLocalization.ptBR, "Está grávida ou amamentando?", "pregnancy"),
        (AppLocalization.ptBR, "Tem alguma condição de pele?", "skinConditions"),
        (AppLocalization.en, "Do you take any medication?", "medication"),
        (AppLocalization.en, "Have you had a sunburn in the last weeks?", "sunExposure"),
        (AppLocalization.es, "¿Está embarazada?", "pregnancy"),
        (AppLocalization.es, "¿Tiene alergias?", "allergies"),
        (AppLocalization.fr, "Avez-vous des allergies ?", "allergies"),
        (AppLocalization.fr, "Prenez-vous des médicaments ?", "medication"),
        (AppLocalization.de, "Nehmen Sie Medikamente?", "medication"),
        (AppLocalization.de, "Sind Sie schwanger oder stillen Sie?", "pregnancy")
    ])
    func matches(localization: AppLocalization, line: String, key: String) throws {
        #expect(FormImportHealthRules.matchKey(for: line, in: try catalog(localization)) == key)
    }

    @Test("A line on a topic the health form does not ask stays hers", arguments: [
        "Usa ácidos na pele?", "Já teve queloide?", "Qual o seu tipo de pele?", "Usa protetor solar todo dia?"
    ])
    func noMatch(line: String) throws {
        #expect(FormImportHealthRules.matchKey(for: line, in: try catalog(.ptBR)) == nil)
    }

    @Test("The canvas form: three switched on, three of hers, name, date and signature left out")
    func canvasForm() throws {
        func asked(
            _ line: Int, _ text: String, _ kind: FormQuestionKind = .yesNo, _ options: [String] = []
        ) -> FormImportQuestion {
            let answers = kind == .yesNo ? [FormOption.yes, .no] : options.map { FormOption(text: $0) }
            let question = CustomFormQuestion(text: text, kind: kind, options: answers)
            return FormImportQuestion(question: question, line: line, source: text)
        }
        // The canvas paper as the layout reading gives it.
        let draft = FormImportDraft(title: nil, questions: [
            asked(2, "Tem alguma alergia?"), asked(3, "Toma algum remédio?"), asked(4, "Usa ácidos na pele?"),
            asked(5, "Está grávida ou amamentando?"), asked(6, "Já teve queloide?"),
            asked(7, "Qual o seu tipo de pele?", .singleChoice, ["seca", "oleosa", "mista"]),
            asked(8, "Tem alergia a algum cosmético?", .text)
        ], leftOut: [
            FormImportLeftOut(line: 1, text: "Nome: Data:", reason: .personalDetails),
            FormImportLeftOut(line: 9, text: "Assinatura:", reason: .personalDetails)
        ])
        let split = FormImportHealthRules.split(draft, catalog: try catalog(.ptBR))
        #expect(split.matches.map(\.key) == ["allergies", "medication", "pregnancy"])
        #expect(split.matches.map(\.line) == [2, 3, 5])
        #expect(split.own.map(\.question.text) == [
            "Usa ácidos na pele?", "Já teve queloide?", "Qual o seu tipo de pele?"
        ])
        #expect(split.leftOut.map(\.reason) == [.personalDetails, .personalDetails])
    }

    @Test("Her questions become health questions: yes or no, choices, and text for the rest")
    func ownQuestion() {
        let yesNo = FormImportHealthRules.ownQuestion(from: CustomFormQuestion(text: "Keloids?", kind: .yesNo))
        let choices = FormImportHealthRules.ownQuestion(from: CustomFormQuestion(
            text: "Skin", kind: .singleChoice, options: [FormOption(text: "dry"), FormOption(text: "oily")]
        ))
        let number = FormImportHealthRules.ownQuestion(from: CustomFormQuestion(text: "How many?", kind: .number))
        #expect(yesNo.kind == .yesNo && yesNo.options.isEmpty && HealthOwnQuestion.isOwnKey(yesNo.key))
        #expect(choices.kind == .choices && choices.options.map(\.name) == ["dry", "oily"])
        #expect(choices.options.map(\.key) == ["o1", "o2"])
        #expect(number.kind == .text)
    }

    @Test("Saving switches the matches on and adds hers as the next version, without doubling a question she has")
    func template() throws {
        let catalog = makeHealthCatalog()
        let existing = HealthOwnQuestion(prompt: "Keloids?", kind: .yesNo)
        let current = HealthFormTemplate(
            version: 1, questionKeys: ["allergies"], reviewEveryMonths: 12, createdAt: TestClock.now,
            ownQuestions: [existing]
        )
        let imported = FormHealthImport(
            matches: [.init(key: "medication", line: 2, source: "Medication?")],
            own: [
                FormImportQuestion(question: CustomFormQuestion(text: "keloids?", kind: .yesNo), line: 3,
                                   source: "keloids?"),
                FormImportQuestion(question: CustomFormQuestion(text: "Acids?", kind: .yesNo), line: 4,
                                   source: "Acids?")
            ],
            leftOut: []
        )
        let next = FormImportHealthRules.template(after: imported, current: current, catalog: catalog,
                                                  now: TestClock.now)
        #expect(next.version == 2)
        #expect(next.ownQuestions.map(\.prompt) == ["Keloids?", "Acids?"])
        #expect(next.ownQuestions.first?.key == existing.key)
        // D364: the match comes after what she already asks, and her new question last.
        let added = try #require(next.ownQuestions.last?.key)
        #expect(next.allQuestionKeys == ["allergies", existing.key, "medication", added])
    }
}
