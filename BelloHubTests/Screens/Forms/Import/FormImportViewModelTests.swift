//
//  FormImportViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The import flow without screens: read, choose what it is, review, save as her form (Pro) or into her health form
/// (free), and the failures on the way.
@MainActor
@Suite("FormImportViewModel")
struct FormImportViewModelTests {
    private let lines = [
        "ANAMNESIS FORM",
        "Name: ______",
        "Do you have any allergies? ( ) Yes ( ) No",
        "Do you use acids on your skin? ( ) Yes ( ) No",
        "Skin type: dry, oily, combination",
        "Signature: ______"
    ]

    private func makeModel(
        reader: FakeFormTextReader? = nil, hasPro: Bool = true, repository: InMemoryClientRecordRepository? = nil,
        model: FakeFormDraftModel = FakeFormDraftModel(.deviceNotEligible)
    ) -> (FormImportViewModel, InMemoryClientRecordRepository) {
        let repository = repository ?? InMemoryClientRecordRepository()
        let forms = FormsService(repository: repository, access: { FormsAccess(hasPro: hasPro) },
                                 now: { TestClock.now })
        let viewModel = FormImportViewModel(
            reader: reader ?? FakeFormTextReader(lines: lines), model: model, forms: forms, templates: repository,
            professions: [.esthetician], catalogProvider: FakeHealthFormCatalogProvider(),
            locale: Locale(identifier: "en_US"), now: { TestClock.now }
        )
        return (viewModel, repository)
    }

    @Test("Reading opens What is it?; a failure stays on the first screen and says why")
    func reading() async {
        let (viewModel, _) = makeModel()
        await viewModel.readAsync(.images([]))
        #expect(viewModel.path == [.kind] && viewModel.read?.lines == lines && viewModel.readError == nil)

        let (failing, _) = makeModel(reader: FakeFormTextReader(failing: .wordUnreadable))
        await failing.readAsync(.images([]))
        #expect(failing.path.isEmpty && failing.readError == .wordUnreadable)
    }

    @Test("Without a consent package the consent choice is not offered")
    func kinds() {
        let (viewModel, _) = makeModel()
        #expect(viewModel.kinds == [.health, .questions])
    }

    @Test("Without Pro, Other questions and Consent carry the Pro badge up front; the health form never does")
    func proBadges() {
        let forms = FormsService(repository: InMemoryClientRecordRepository(), access: { FormsAccess(hasPro: false) })
        let make = { (lacksPro: Bool) in
            FormImportViewModel(
                reader: FakeFormTextReader(lines: self.lines), model: FakeFormDraftModel(.deviceNotEligible),
                forms: forms, templates: nil, professions: [], catalogProvider: FakeHealthFormCatalogProvider(),
                allowsConsent: true, lacksPro: lacksPro
            )
        }
        let withoutPro = make(true)
        #expect(withoutPro.kinds.filter(withoutPro.showsPro) == [.questions, .consent])
        let withPro = make(false)
        #expect(withPro.kinds.filter(withPro.showsPro).isEmpty)
    }

    @Test("Other questions: the review gets the paper's title and every line, marked or not; saving makes her form")
    func questions() async throws {
        let (viewModel, repository) = makeModel()
        await viewModel.readAsync(.images([]))
        viewModel.kind = .questions
        await viewModel.proceedAsync()
        #expect(viewModel.path == [.kind, .questions])
        #expect(viewModel.title == "Anamnesis form")
        #expect(viewModel.questions.map(\.question.kind) == [.text, .yesNo, .yesNo, .singleChoice, .signature])
        #expect(viewModel.questions.first?.review == .alreadyKnown)
        #expect(viewModel.leftOut.isEmpty)
        #expect(viewModel.documentQuestionCount == 5)

        viewModel.delete(viewModel.questions[0].id)
        viewModel.delete(viewModel.questions[1].id)
        await viewModel.saveQuestionsAsync()
        guard case .form(let form)? = viewModel.saved else {
            Issue.record("not saved")
            return
        }
        #expect(form.questions.count == 3 && form.title == "Anamnesis form")
        #expect(await repository.customForms().count == 1)
    }

    @Test("Without Pro, saving her form says Pro is needed and saves nothing")
    func needsPro() async throws {
        let (viewModel, repository) = makeModel(hasPro: false)
        await viewModel.readAsync(.images([]))
        viewModel.kind = .questions
        await viewModel.proceedAsync()
        await viewModel.saveQuestionsAsync()
        #expect(viewModel.saved == nil && viewModel.errorMessage != nil)
        #expect(await repository.customForms().isEmpty)
    }

    @Test("Health form: matches switch on, the rest become hers, and saving is the next version (free)")
    func health() async throws {
        let (viewModel, repository) = makeModel(hasPro: false)
        await viewModel.readAsync(.images([]))
        viewModel.kind = .health
        await viewModel.proceedAsync()
        #expect(viewModel.path == [.kind, .health])
        let health = try #require(viewModel.health)
        #expect(health.matches.map(\.key) == ["allergies"])
        #expect(health.own.map(\.question.text) == ["Do you use acids on your skin?", "Skin type"])

        await viewModel.saveHealthAsync()
        #expect(viewModel.saved == .health(version: 2))
        let templates = await repository.healthFormTemplates()
        let current = try #require(HealthFormTemplateRules.current(of: templates))
        #expect(current.version == 2 && current.asks("allergies"))
        #expect(current.ownQuestions.map(\.kind) == [.yesNo, .choices])
    }

    @Test("With Apple Intelligence deciding what the parser flagged, the review says so; nothing else changes")
    func method() async {
        let model = FakeFormDraftModel(.available) { _ in .one }
        let reader = FakeFormTextReader(lines: lines + ["Treatments: ( ) Peeling ( ) Laser ( ) Microneedling"])
        let (viewModel, _) = makeModel(reader: reader, model: model)
        #expect(viewModel.availability == .available)
        await viewModel.readAsync(.images([]))
        viewModel.kind = .questions
        await viewModel.proceedAsync()
        #expect(viewModel.method == .intelligence && model.calls == 1)
        #expect(viewModel.questions.allSatisfy { $0.review != .choiceKind })
        #expect(viewModel.buildProgress == nil && !viewModel.isBuilding)
    }

    @Test("The read's bar follows the reader page by page, and is gone once it is read")
    func readProgress() async {
        let reader = FakeFormTextReader(lines: lines)
        reader.steps = (0...3).map { FormImportProgress(stage: .reading, done: $0, total: 3) }
        let (viewModel, _) = makeModel(reader: reader)
        await viewModel.readAsync(.images([]))
        #expect(viewModel.readProgress == nil && viewModel.path == [.kind])
    }

    @Test("Stopping the read says nothing and stays on the first screen")
    func cancelled() async {
        let (viewModel, _) = makeModel(reader: FakeFormTextReader(failing: .cancelled))
        await viewModel.readAsync(.images([]))
        #expect(viewModel.readError == nil && viewModel.path.isEmpty && !viewModel.isReading)
    }

    @Test("The review keeps the document's words to the client and saves them as the form's description")
    func details() async throws {
        let reader = FakeFormTextReader(lines: [
            "SKIN FORM",
            "Please answer every question as honestly as you can, so the session is planned around you.",
            "1. Do you have any allergies? ( ) Yes ( ) No"
        ])
        let (viewModel, _) = makeModel(reader: reader)
        await viewModel.readAsync(.images([]))
        viewModel.kind = .questions
        await viewModel.proceedAsync()
        #expect(viewModel.details.hasPrefix("Please answer every question"))
        await viewModel.saveQuestionsAsync()
        guard case .form(let form)? = viewModel.saved else {
            Issue.record("not saved")
            return
        }
        #expect(form.details == viewModel.details)
    }
}
