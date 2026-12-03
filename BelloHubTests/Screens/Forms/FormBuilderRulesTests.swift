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
}
