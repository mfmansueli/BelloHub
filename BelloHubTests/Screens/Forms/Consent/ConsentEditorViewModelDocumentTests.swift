//
//  ConsentEditorViewModelDocumentTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D227, F5b: her own document as the consent, initials, image use in her words; D228: a new version asks again.
@MainActor
@Suite("ConsentEditorViewModel document")
struct ConsentEditorViewModelDocumentTests {
    private let file = URL(filePath: "/tmp/termo-peeling.pdf")

    private func makeModel(
        form: CustomForm? = nil, renderer: FakeConsentDocumentRenderer = FakeConsentDocumentRenderer(),
        repository: InMemoryClientRecordRepository = InMemoryClientRecordRepository(),
        failure: (any Error)? = nil
    ) async throws -> ConsentEditorViewModel {
        let forms = FormsService(repository: repository, access: { FormsAccess(hasPro: true) })
        if let form { try await repository.save(form) }
        try await forms.load()
        let reader = FakeConsentDocumentReader(files: ["termo-peeling.pdf": FakeConsentDocumentReader.pdf(
            named: "termo-peeling.pdf"
        )], failure: failure)
        return ConsentEditorViewModel(
            form: form ?? ConsentEditorRules.blank(now: formsNow, rule: .off), rule: .off, forms: forms,
            files: reader, renderer: renderer
        )
    }

    @Test("Attaching draws the pages, asks for initials, names the consent after the file and saves the pages")
    func attachAndSave() async throws {
        let repository = InMemoryClientRecordRepository()
        let viewModel = try await makeModel(repository: repository)
        viewModel.mode = .document
        await viewModel.attachAsync(.success(file))
        let attachment = try #require(viewModel.attachment)
        #expect(attachment.pages.count == 2 && viewModel.asksInitials && viewModel.title == "termo-peeling")
        #expect(!viewModel.canReadPaper, "the paper reading is for the words, not the document")

        let saved = try #require(await viewModel.saveAsync())
        #expect(saved.consent?.attachment == attachment && saved.consent?.text.isEmpty == true)
        #expect(saved.consent?.asksInitials == true)
        for page in attachment.pages {
            #expect(await repository.consentPage(sha256: page.sha256) != nil)
        }
        #expect(await viewModel.pageData(attachment.pages[0].sha256) != nil)
    }

    @Test("Too many pages or an unreadable file says why and attaches nothing")
    func problems() async throws {
        let tooMany = try await makeModel(renderer: FakeConsentDocumentRenderer(failure: .tooManyPages))
        await tooMany.attachAsync(.success(file))
        #expect(tooMany.attachProblem == .tooManyPages && tooMany.attachment == nil)
        let unreadable = try await makeModel()
        await unreadable.attachAsync(.success(URL(filePath: "/tmp/other.pdf")))
        #expect(unreadable.attachProblem == .unreadable)
        let cancelled = try await makeModel()
        await cancelled.attachAsync(.failure(CocoaError(.userCancelled)))
        #expect(cancelled.attachProblem == nil)
    }

    @Test("A document still syncing with iCloud says so, as the form import does, and attaches nothing")
    func stillInICloud() async throws {
        let viewModel = try await makeModel(failure: CoordinatedFileError.notOnThisIPhone)
        await viewModel.attachAsync(.success(file))
        #expect(viewModel.attachProblem == .fileInICloud(.notOnThisIPhone) && viewModel.attachment == nil)
        #expect(viewModel.attachProblem?.message.key == "formImport.error.notOnThisIPhone")
    }

    @Test("Image use on with none of her words is not saved; with them it is part of what is signed")
    func imageUse() async throws {
        let viewModel = try await makeModel()
        viewModel.title = "Peel"
        viewModel.text = "Her words."
        viewModel.asksImageUse = true
        #expect(await viewModel.saveAsync() == nil && viewModel.lacksImageUseWords)
        viewModel.imageUseText = "Photos on my page."
        let saved = try #require(await viewModel.saveAsync())
        #expect(saved.consent?.imageUse == "Photos on my page.")
        #expect(saved.consent?.hash != ConsentTextHash.hash(of: "Her words."))
        viewModel.imageUseText = String(repeating: "a", count: 900)
        #expect(viewModel.imageUseText.count == FormConsentText.maxImageUseCharacters)
    }

    @Test("A new version of a sent consent keeps her answer to A24a; the selfie alone changes it in place")
    func newVersion() async throws {
        let sent = makeConsentForm(asksSelfie: false)
        let viewModel = try await makeModel(form: sent)
        viewModel.asksSelfie = true
        #expect(!viewModel.makesNewVersion)
        viewModel.text = "Other words."
        #expect(viewModel.makesNewVersion && viewModel.signedEarlier == 0)
        let saved = try #require(await viewModel.saveAsync(asksSignedAgain: true))
        #expect(saved.version == 2 && saved.consent?.asksSignedAgain == true && saved.consent?.asksSelfie == true)
    }
}
