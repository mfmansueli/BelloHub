//
//  FormImportRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The line-to-question rule (D189) with lines from paper forms in five languages: English, Portuguese, Spanish,
/// French and German.
@Suite("FormImportRules")
struct FormImportRulesTests {
    private func question(_ line: String) throws -> CustomFormQuestion {
        try #require(FormImportRules.question(from: line))
    }

    // MARK: - Yes or no

    @Test("A trailing yes/no block makes a yes or no question, in five languages", arguments: [
        ("Do you have any allergies? ( ) Yes ( ) No", "Do you have any allergies?"),
        ("Tem alguma alergia? ( ) Sim ( ) Não", "Tem alguma alergia?"),
        ("¿Toma algún medicamento? Sí / No", "¿Toma algún medicamento?"),
        ("Êtes-vous enceinte ? ☐ Oui ☐ Non", "Êtes-vous enceinte ?"),
        ("Haben Sie Allergien? [ ] Ja [ ] Nein", "Haben Sie Allergien?"),
        ("Fuma? Sim ( ) Não ( )", "Fuma?")
    ])
    func yesNo(line: String, text: String) throws {
        let read = try question(line)
        #expect(read.kind == .yesNo)
        #expect(read.text == text)
        #expect(read.options.map(\.id) == [FormOption.yesID, FormOption.noID])
    }

    @Test("A short follow-up after the yes/no block still makes it yes or no")
    func yesNoWithFollowUp() throws {
        let read = try question("Toma algum remédio? ( ) Sim ( ) Não  Qual?")
        #expect(read.kind == .yesNo && read.text == "Toma algum remédio?")
    }

    @Test("Only one of the two answers is not a yes/no block")
    func onlyOneAnswer() throws {
        let read = try question("Do you smoke? No")
        #expect(read.kind == .text)
    }

    // MARK: - Choices

    @Test("Choices after the question make one choice, in five languages", arguments: [
        ("Skin type: dry, oily, combination", "Skin type", ["dry", "oily", "combination"]),
        ("Tipo de pele: ( ) seca ( ) oleosa ( ) mista", "Tipo de pele", ["seca", "oleosa", "mista"]),
        ("Tipo de piel: seca / grasa / mixta", "Tipo de piel", ["seca", "grasa", "mixta"]),
        ("Type de peau : ☐ sèche ☐ grasse ☐ mixte", "Type de peau", ["sèche", "grasse", "mixte"]),
        ("Hauttyp: trocken, fettig, Mischhaut", "Hauttyp", ["trocken", "fettig", "Mischhaut"])
    ])
    func choices(line: String, text: String, options: [String]) throws {
        let read = try question(line)
        #expect(read.kind == .singleChoice)
        #expect(read.text == text)
        #expect(read.options.map(\.text) == options)
    }

    @Test("A sentence after a question mark is not a list of choices")
    func sentenceIsNotChoices() throws {
        let read = try question("Fuma? Se sim, quantos por dia?")
        #expect(read.kind == .text)
    }

    // MARK: - Text and number

    @Test("A line ending in a colon or a question mark is a text question, without the colon", arguments: [
        ("Products you use at home: ________", "Products you use at home"),
        ("Medicamentos que usa:", "Medicamentos que usa"),
        ("¿Qué productos usa en casa?", "¿Qué productos usa en casa?"),
        ("Quels soins faites-vous à la maison ?", "Quels soins faites-vous à la maison ?"),
        ("Welche Produkte verwenden Sie?", "Welche Produkte verwenden Sie?")
    ])
    func text(line: String, text: String) throws {
        let read = try question(line)
        #expect(read.kind == .text && read.text == text)
    }

    @Test("\"How many\" makes a number, in five languages", arguments: [
        "How many hours do you sleep?", "Quantos copos de água bebe por dia?", "¿Cuántas horas duerme?",
        "Combien de verres d'eau buvez-vous ?", "Wie viele Stunden schlafen Sie?"
    ])
    func number(line: String) throws {
        #expect(try question(line).kind == .number)
    }

    @Test("List numbers and bullets are dropped from the start")
    func bullets() throws {
        #expect(try question("3. Tem alergia?").text == "Tem alergia?")
        #expect(try question("• Usa protetor solar?").text == "Usa protetor solar?")
        #expect(try question("b) Any medication?").text == "Any medication?")
    }

    // MARK: - Left out

    @Test("Name, date, signature and contact lines are personal details, in five languages", arguments: [
        "Name: ______________", "Nome completo:", "Data: __/__/____", "Assinatura do cliente", "Fecha:",
        "Firma", "Signature du client", "Nom et prénom", "Unterschrift:", "Geburtsdatum", "E-mail:"
    ])
    func personalDetails(line: String) {
        #expect(FormImportRules.isPersonalDetail(line))
    }

    @Test("A question that starts with a personal word is still a question")
    func questionStartingWithDate() {
        #expect(!FormImportRules.isPersonalDetail("Data da última depilação?"))
        #expect(!FormImportRules.isPersonalDetail("Name of your dermatologist and the products she gave you here"))
    }

    // MARK: - Whole form

    @Test("A form: the heading is the title, the answers on the next line join their question, details are left out")
    func wholeForm() throws {
        let draft = FormImportRules.draft(from: [
            "FICHA DE ANAMNESE",
            "Nome: ______________   ",
            "1. Tem alguma alergia?",
            "( ) Sim ( ) Não",
            "Qual o seu tipo de pele?",
            "( ) Seca ( ) Oleosa ( ) Mista",
            "Medicamentos que usa: ______",
            "",
            "Declaro que as informações acima são verdadeiras e que avisarei a profissional sobre qualquer mudança "
                + "no meu estado de saúde antes de cada atendimento realizado.",
            "Assinatura: ____________"
        ])
        #expect(draft.title == "Ficha de anamnese")
        #expect(draft.questions.map(\.question.text) == [
            "Tem alguma alergia?", "Qual o seu tipo de pele?", "Medicamentos que usa"
        ])
        #expect(draft.questions.map(\.question.kind) == [.yesNo, .singleChoice, .text])
        #expect(draft.questions[1].question.options.map(\.text) == ["Seca", "Oleosa", "Mista"])
        #expect(draft.questions.map(\.line) == [3, 5, 7])
        #expect(draft.leftOut.map(\.reason) == [.personalDetails, .notAQuestion, .personalDetails])
        #expect(draft.leftOut.map(\.line) == [2, 9, 10])
    }

    @Test("A blank page gives an empty draft")
    func blank() {
        #expect(FormImportRules.draft(from: ["", "   ", "____", "1."]) == .empty)
    }

    // MARK: - Holding the AI to the paper

    @Test("A question or a choice the model made up is dropped; a choice question left with one choice is text")
    func keepsToSource() {
        let lines = ["Do you use acids on your skin? ( ) Yes ( ) No", "Skin type: dry, oily"]
        let kept = FormImportRules.keepsToSource([
            CustomFormQuestion(text: "Do you use acids on your skin?", kind: .yesNo, options: [.yes, .no]),
            CustomFormQuestion(text: "Have you been diagnosed with rosacea by a doctor?", kind: .yesNo),
            CustomFormQuestion(text: "Skin type", kind: .singleChoice,
                               options: [FormOption(text: "dry"), FormOption(text: "sensitive")])
        ], lines: lines)
        #expect(kept.map(\.text) == ["Do you use acids on your skin?", "Skin type"])
        #expect(kept.map(\.kind) == [.yesNo, .text])
        #expect(kept[1].options.isEmpty)
    }

    @Test("Each model question is placed on the line it came from")
    func located() {
        let lines = ["SKIN FORM", "Name:", "Do you use acids on your skin? ( ) Yes ( ) No", "Skin type: dry, oily"]
        let located = FormImportRules.located([
            CustomFormQuestion(text: "Do you use acids on your skin?", kind: .yesNo),
            CustomFormQuestion(text: "Skin type", kind: .singleChoice)
        ], in: lines)
        #expect(located.map(\.line) == [3, 4])
    }
}
