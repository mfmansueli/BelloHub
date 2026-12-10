//
//  FormBuilderRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormBuilderRules")
struct FormBuilderRulesTests {
    @Test("A save that made a new version names it")
    func savedMessage() {
        let created = FormBuilderRules.savedMessage(.created(makeSkinForm()))
        let saved = FormBuilderRules.savedMessage(.updated(makeSkinForm()))
        let next = FormBuilderRules.savedMessage(.newVersion(makeSkinForm(version: 2)))
        #expect(!created.isEmpty && !saved.isEmpty && created != saved)
        #expect(next.contains("2"))
    }

    @Test("At least one question shows only after she tried to save an empty form")
    func emptyWarning() {
        #expect(!FormBuilderRules.showsEmptyWarning(questionCount: 0, triedToFinish: false))
        #expect(FormBuilderRules.showsEmptyWarning(questionCount: 0, triedToFinish: true))
        #expect(!FormBuilderRules.showsEmptyWarning(questionCount: 1, triedToFinish: true))
    }

    @Test("Next question is offered while the form has room for the one written and one more")
    func nextQuestion() {
        let most = CustomFormRules.maxQuestions
        #expect(FormBuilderRules.offersNextQuestion(savedCount: 0, isNew: true))
        #expect(FormBuilderRules.offersNextQuestion(savedCount: most - 2, isNew: true))
        #expect(!FormBuilderRules.offersNextQuestion(savedCount: most - 1, isNew: true))
        #expect(FormBuilderRules.offersNextQuestion(savedCount: most - 1, isNew: false))
        #expect(!FormBuilderRules.offersNextQuestion(savedCount: most, isNew: false))
    }

    @Test("Each kind has its own icon and area: questions, sections and signatures pink, photos violet, files blue")
    func itemKinds() {
        #expect(FormItemKind(.singleChoice) == .question && FormItemKind(.photoRequest) == .photos)
        #expect(FormItemKind(.fileRequest) == .files)
        #expect(FormItemKind(.section) == .section && FormItemKind(.signature) == .signature)
        #expect(FormItemKind.question.area == .forms && FormItemKind.photos.area == .clients)
        #expect(FormItemKind.files.area == .agenda && FormItemKind.signature.area == .forms)
        #expect(Set(FormItemKind.allCases.map(\.identifier)).count == 5)
        #expect(FormItemKind.question.requestKind == nil && FormItemKind.photos.requestKind == .photoRequest)
        #expect(FormItemKind.allCases == [.question, .section, .photos, .files, .signature])
        #expect(FormItemKind.tiles == [.question, .photos, .files] && FormItemKind.signature.detail == nil)
    }
}
