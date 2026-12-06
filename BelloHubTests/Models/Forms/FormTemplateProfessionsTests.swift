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
    /// The templates added for every profession, with their professions and question counts (photo and file
    /// requests included).
    private struct Added {
        let key: String
        let profession: ProfessionID
        let questions: Int
    }

    private let added = [
        Added(key: "browDesign", profession: .lash, questions: 6),
        Added(key: "beforeSession", profession: .tattoo, questions: 8),
        Added(key: "firstWaxing", profession: .waxing, questions: 6),
        Added(key: "yourBraids", profession: .braids, questions: 6),
        Added(key: "beforeProcedure", profession: .injectables, questions: 7),
        Added(key: "reviewTwoWeeks", profession: .injectables, questions: 4),
        Added(key: "yourFeet", profession: .footcare, questions: 6)
    ]

    /// One photo or file request of a template, as the client gets it: its kind, its purpose (photos) and how many.
    private struct Request: Equatable, CustomStringConvertible {
        let kind: FormQuestionKind
        let purpose: PhotoKind?
        let count: Int

        static func photo(_ purpose: PhotoKind, _ count: Int) -> Request {
            Request(kind: .photoRequest, purpose: purpose, count: count)
        }

        static func file(_ count: Int) -> Request { Request(kind: .fileRequest, purpose: nil, count: count) }

        init(kind: FormQuestionKind, purpose: PhotoKind?, count: Int) {
            self.kind = kind
            self.purpose = purpose
            self.count = count
        }

        init(_ question: CustomFormQuestion) {
            self.init(kind: question.kind, purpose: question.photo?.purpose,
                      count: FormRequestRules.itemCount(of: question))
        }

        var description: String { "\(kind.rawValue) \(purpose?.rawValue ?? "-") \(count)" }
    }

    /// The plan's "every profession" table: what each template asks the client to photograph or send, in order.
    private let requests: [String: [Request]] = [
        "facialAssessment": [.photo(.before, 3)], "hairHistory": [.photo(.before, 4)],
        "nailHabits": [.photo(.before, 2)], "eventBrief": [.photo(.before, 3), .photo(.before, 1)],
        "healingCheck": [.photo(.progress, 2)], "styleBrief": [.photo(.before, 4)],
        "browDesign": [.photo(.before, 1)], "beforeSession": [.photo(.before, 2)],
        "yourBraids": [.photo(.before, 2)], "beforeProcedure": [.photo(.before, 4), .file(2)],
        "reviewTwoWeeks": [.photo(.progress, 4)], "yourFeet": [.photo(.before, 2), .file(2)]
    ]

    @Test("Each template asks for the plan's photos and files, optional, in every language",
          arguments: AppLocalization.allCases)
    func requests(localization: AppLocalization) throws {
        let library = try BundleFormTemplateLibraryProvider().library(for: localization)
        for template in library.templates {
            let asked = template.form.questions.filter(\.kind.isRequest)
            let expected = requests[template.key, default: []]
            #expect(asked.map(Request.init) == expected, "\(template.key) in \(localization)")
            #expect(asked.allSatisfy { !$0.isRequired && !$0.text.isEmpty }, "\(template.key) in \(localization)")
            #expect(FormRequestRules.itemCount(of: template.form.questions) <= FormRequestRules.maxItemsPerForm)
            #expect(FormRequestRules.asksForItems(template.form.questions) == !asked.isEmpty)
        }
    }

    @Test("No waxing template ever asks for a photo: the areas are intimate (forms plan, section 10)")
    func waxingAsksNoPhoto() throws {
        let library = try BundleFormTemplateLibraryProvider().library(for: .en)
        for template in library.templates(for: [.waxing]) {
            #expect(!template.form.questions.contains { $0.kind == .photoRequest }, "\(template.key)")
        }
    }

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
