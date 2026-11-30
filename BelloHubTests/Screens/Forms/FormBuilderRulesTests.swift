//
//  FormBuilderRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormBuilderRules")
struct FormBuilderRulesTests {
    @Test("Only a change in the words or the content counts as a change")
    func differs() {
        let form = makeSkinForm()
        #expect(!FormBuilderRules.differs(form, from: form))
        var spaced = form
        spaced.title = "  Skin follow-up "
        #expect(!FormBuilderRules.differs(spaced, from: form))
        var renamed = form
        renamed.title = "Skin check"
        #expect(FormBuilderRules.differs(renamed, from: form))
        var fewer = form
        fewer.questions.removeLast()
        #expect(FormBuilderRules.differs(fewer, from: form))
    }

    @Test("A save that made a new version names it")
    func savedMessage() {
        let created = FormBuilderRules.savedMessage(.created(makeSkinForm()))
        let saved = FormBuilderRules.savedMessage(.updated(makeSkinForm()))
        let next = FormBuilderRules.savedMessage(.newVersion(makeSkinForm(version: 2)))
        #expect(!created.isEmpty && !saved.isEmpty && created != saved)
        #expect(next.contains("2"))
    }
}
