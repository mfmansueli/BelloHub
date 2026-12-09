//
//  FormImportViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The import flow without screens: read, the kind suggested and changed in the review (D225), the lines not used and
/// what she adds, save as her form (Pro) or into her health form (free), and the failures on the way.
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

    @Test("Reading opens the review on the suggested kind; a failure stays on the first screen and says why")
    func reading() async {
        let (viewModel, _) = makeModel()
        await viewModel.readAsync(.images([]))
        #expect(viewModel.path == [.review] && viewModel.read?.lines == lines && viewModel.readError == nil)
        #expect(viewModel.kind == .questions && viewModel.suggestedKind == .questions)

        let (failing, _) = makeModel(reader: FakeFormTextReader(failing: .wordUnreadable))
        await failing.readAsync(.images([]))
        #expect(failing.path.isEmpty && failing.readError == .wordUnreadable)

        let (picked, _) = makeModel()
        picked.start(.failure(.tooLarge))
        #expect(picked.readError == .tooLarge && picked.path.isEmpty)
    }

    @Test("Without a consent editor the Type picker offers no consent")
    func kinds() {
        let (viewModel, _) = makeModel()
        #expect(viewModel.kinds == [.questions, .health])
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
        #expect(withoutPro.kinds == [.questions, .health, .consent])
        let withPro = make(false)
        #expect(withPro.kinds.filter(withPro.showsPro).isEmpty)
    }

    @Test("Other questions: the review gets the title and questions, the name line left out; saving makes her form")
    func questions() async throws {
        let (viewModel, repository) = makeModel()
        await viewModel.readAsync(.images([]))
        #expect(viewModel.path == [.review])
        #expect(viewModel.title == "Anamnesis form")
        #expect(viewModel.questions.map(\.question.kind) == [.yesNo, .yesNo, .singleChoice, .signature])
        #expect(viewModel.leftOut.map(\.reason) == [.personalDetails])
        #expect(viewModel.documentQuestionCount == 4)

        viewModel.delete(viewModel.questions[0].id)
        viewModel.delete(viewModel.questions[1].id)
        await viewModel.saveQuestionsAsync()
        guard case .form(let form)? = viewModel.saved else {
            Issue.record("not saved")
            return
        }
        #expect(form.questions.count == 2 && form.title == "Anamnesis form")
        #expect(await repository.customForms().count == 1)
    }

    @Test("Without Pro, saving her form says Pro is needed and saves nothing")
    func needsPro() async throws {
        let (viewModel, repository) = makeModel(hasPro: false)
        await viewModel.readAsync(.images([]))
        await viewModel.saveQuestionsAsync()
        #expect(viewModel.saved == nil && viewModel.errorMessage != nil)
        #expect(await repository.customForms().isEmpty)
    }

    @Test("Health form: matches switch on, the rest become hers, and saving is the next version (free)")
    func health() async throws {
        let (viewModel, repository) = makeModel(hasPro: false)
        await viewModel.readAsync(.images([]))
        viewModel.choose(.health)
        #expect(viewModel.path == [.review] && viewModel.kind == .health)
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
        #expect(viewModel.readProgress == nil && viewModel.path == [.review])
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
        #expect(viewModel.details.hasPrefix("Please answer every question"))
        await viewModel.saveQuestionsAsync()
        guard case .form(let form)? = viewModel.saved else {
            Issue.record("not saved")
            return
        }
        #expect(form.details == viewModel.details)
    }

    @Test("A paper that is mostly text goes to the consent editor, untouched; choosing Consent does too")
    func consent() async {
        let prose = Array(
            repeating: "I declare that I was told about the treatment, its care and what it may cause.", count: 5
        )
        let forms = FormsService(repository: InMemoryClientRecordRepository(), access: { FormsAccess(hasPro: true) })
        let viewModel = FormImportViewModel(
            reader: FakeFormTextReader(lines: ["CONSENT"] + prose + ["Signature: ______"]),
            model: FakeFormDraftModel(.deviceNotEligible), forms: forms, templates: nil, professions: [],
            catalogProvider: FakeHealthFormCatalogProvider(), allowsConsent: true
        )
        await viewModel.readAsync(.images([]))
        #expect(viewModel.consentRead == viewModel.read && viewModel.path.isEmpty)

        let (form, _) = makeModel()
        await form.readAsync(.images([]))
        form.choose(.consent)
        #expect(form.consentRead == nil, "without the consent editor the choice does nothing")
    }

    @Test("A Not used line becomes a question where it stood, and leaves the list; Add appends what she made")
    func unusedAndAdd() async throws {
        let (viewModel, _) = makeModel()
        await viewModel.readAsync(.images([]))
        let before = viewModel.unused.count
        let line = try #require(viewModel.unused.first { $0.text.hasPrefix("Name") })
        let made = viewModel.use(line)
        #expect(made.text == "Name" && viewModel.unused.count == before - 1 && !viewModel.unused.contains(line))
        let texts = viewModel.questions.map(\.question.text)
        let name = try #require(texts.firstIndex(of: "Name"))
        let acids = try #require(texts.firstIndex { $0.contains("acids") })
        #expect(name < acids, "the name line stood before the acids question on the paper")

        let signatures = viewModel.questions.filter { $0.question.kind == .signature }.count
        let signature = try #require(viewModel.newItem(.signature))
        viewModel.update(signature)
        #expect(viewModel.questions.last?.question.id == signature.id)
        #expect(viewModel.canAdd(.signature) == (signatures + 1 < 2), "two signatures at most")

        viewModel.choose(.health)
        let health = try #require(viewModel.health)
        let own = health.own.count
        let question = CustomFormRules.withKind(.yesNo, CustomFormQuestion(text: "Pregnant?", kind: .text))
        viewModel.update(question)
        #expect(viewModel.health?.own.count == own + 1)
    }
}
