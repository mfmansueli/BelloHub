//
//  FormTemplateProfessionsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The shipped templates cover every profession (forms plan, "every profession", section 10 item 2): the four
/// professions added in D181 and brows got their own, in all fourteen localizations.
@Suite("Form templates: every profession")
struct FormTemplateProfessionsTests {
    /// The templates added for every profession, with their professions and question counts (structure only; the
    /// photo and file requests come with F1's question kinds).
    private struct Added {
        let key: String
        let profession: ProfessionID
        let questions: Int
    }

    private let added = [
        Added(key: "browDesign", profession: .lash, questions: 5),
        Added(key: "beforeSession", profession: .tattoo, questions: 7),
        Added(key: "firstWaxing", profession: .waxing, questions: 6),
        Added(key: "yourBraids", profession: .braids, questions: 5),
        Added(key: "beforeProcedure", profession: .injectables, questions: 5),
        Added(key: "reviewTwoWeeks", profession: .injectables, questions: 3),
        Added(key: "yourFeet", profession: .footcare, questions: 4)
    ]

    @Test("Every language has the nineteen templates, the added ones with their professions and questions",
          arguments: AppLocalization.allCases)
    func added(localization: AppLocalization) throws {
        let library = try BundleFormTemplateLibraryProvider().library(for: localization)
        #expect(library.templates.count == 19)
        for expected in added {
            let template = try #require(library.template(expected.key), "\(expected.key) in \(localization)")
            #expect(template.professions == [expected.profession], "\(expected.key)")
            #expect(template.form.questions.count == expected.questions, "\(expected.key) in \(localization)")
            #expect(!template.form.title.isEmpty && !template.form.details.isEmpty)
            #expect(CustomFormRules.saveIssues(template.form).isEmpty, "\(expected.key) in \(localization)")
        }
    }

    @Test("Every profession but Other has a template of its own, before the ones for everyone",
          arguments: AppLocalization.allCases)
    func everyProfession(localization: AppLocalization) throws {
        let library = try BundleFormTemplateLibraryProvider().library(for: localization)
        for profession in ProfessionID.allCases where profession != .other {
            let offered = library.templates(for: [profession])
            #expect(offered.first?.professions.contains(profession) == true, "\(profession) in \(localization)")
        }
        #expect(library.templates(for: [.other]).allSatisfy { $0.professions.isEmpty })
    }

    @Test("Injectors get both of theirs, in the plan's order")
    func injectables() throws {
        let library = try BundleFormTemplateLibraryProvider().library(for: .en)
        #expect(library.templates(for: [.injectables]).prefix(2).map(\.key) == ["beforeProcedure", "reviewTwoWeeks"])
        #expect(library.templates(for: [.lash]).prefix(2).map(\.key) == ["lashFollowUp", "browDesign"])
    }
}
