//
//  FormPageViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// A saved form's own page and its links: what it counts, what it locks, and what archiving leaves.
@MainActor
@Suite("FormPageViewModel")
struct FormPageViewModelTests {
    private let repository = InMemoryClientRecordRepository()

    private func makeLinks() -> FormLinkService {
        let inbox = FakeInboxRepository()
        let queue = OutboundQueue(
            repository: inbox, defaults: UserDefaults(suiteName: "test.formPage.\(UUID().uuidString)") ?? .standard,
            now: { formsNow }, retryDelays: [.seconds(600)], sleeper: { try await Task.sleep(for: $0) }
        )
        return FormLinkService(
            vault: VaultService(repository: repository), inbox: inbox, queue: queue, now: { formsNow }
        )
    }

    private func makeResponses() -> FormResponseService {
        FormResponseService(source: { [repository] in repository }, now: { formsNow })
    }

    private func makePage(
        hasPro: Bool = true, links: FormLinkService? = nil, responses: FormResponseService? = nil
    ) -> FormPageViewModel {
        let forms = FormsService(
            repository: repository, access: { FormsAccess(hasPro: hasPro) }, now: { formsNow }
        )
        return FormPageViewModel(
            formID: makeID(1), forms: forms,
            responses: responses ?? makeResponses(),
            links: links, clients: repository, toasts: nil
        )
    }

    @Test("It reads the form, its answers and its links, those waiting apart from those that ended")
    func loads() async throws {
        try await repository.save(makeSkinForm(usedAt: formsNow))
        _ = await repository.importFormResponse(makeFormResponse())
        await repository.save(makeFormLink(id: makeID(30)))
        await repository.save(makeFormLink(answeredAt: formsNow, id: makeID(31)))
        let page = makePage(links: makeLinks())
        await page.load()
        #expect(page.form?.title == "Skin follow-up" && page.errorMessage == nil)
        #expect(page.linkList.shown.count == 2 && page.linkList.shown.count { !$0.state.isClosed } == 1)
        #expect(page.answers.count(.all) == 1)
        #expect(!page.isLocked && !page.hasDraft)
    }

    @Test("Without Pro the page reads and Send says when it comes back")
    func locked() async throws {
        try await repository.save(makeSkinForm())
        let page = makePage(hasPro: false)
        await page.load()
        #expect(page.isLocked && page.form != nil)
    }

    @Test("An unsaved change is said on the page")
    func draft() async throws {
        try await repository.save(makeSkinForm())
        await repository.save(CustomFormDraft(
            form: makeSkinForm(), baseVersion: 1, openQuestion: nil, openIndicator: nil, updatedAt: formsNow
        ))
        let page = makePage()
        await page.load()
        #expect(page.hasDraft)
    }

    @Test("Archiving and bringing back change only the list; answers, versions and links stay")
    func archive() async throws {
        try await repository.save(makeSkinForm(usedAt: formsNow))
        _ = await repository.importFormResponse(makeFormResponse())
        await repository.save(makeFormLink())
        let page = makePage(links: makeLinks())
        await page.load()
        await page.setArchivedNow(true)
        #expect(page.form?.isArchived == true)
        #expect(await repository.customForms().count == 1)
        #expect(await repository.formResponses(toForm: makeID(1)).count == 1)
        #expect(await repository.formLinks().count == 1)
        await page.setArchivedNow(false)
        #expect(page.form?.isArchived == false && page.errorMessage == nil)
    }

    @Test("Delete is offered only once links and answers are known to be none; deleting leaves the page")
    func delete() async throws {
        try await repository.save(makeSkinForm())
        let responses = makeResponses()
        let page = makePage(links: makeLinks(), responses: responses)
        await page.load()
        #expect(page.actions != nil && page.actions?.delete == nil, "its answers are not counted yet")
        await responses.load()
        let unread = makePage(responses: responses)
        await unread.load()
        #expect(unread.actions != nil && unread.actions?.delete == nil, "its links are not known")
        let delete = try #require(page.actions?.delete)
        delete()
        let asked = try #require(page.deleting?.item)
        await page.deleteNow(asked)
        #expect(page.isDeleted && page.errorMessage == nil && page.form == nil)
        #expect(await repository.customForms().isEmpty)
    }

    @Test("A sent form has no Delete, and one sent meanwhile is kept and said")
    func keepsSent() async throws {
        try await repository.save(makeSkinForm())
        await repository.save(makeFormLink())
        let responses = makeResponses()
        await responses.load()
        let page = makePage(links: makeLinks(), responses: responses)
        await page.load()
        #expect(page.actions != nil && page.actions?.delete == nil)
        await page.deleteNow(makeSkinForm())
        #expect(!page.isDeleted && page.errorMessage != nil && page.form != nil)
    }

    @Test("Each link says whose it is and how it is")
    func links() async throws {
        _ = try await repository.save(makeClient(id: makeID(500), name: "Ana"))
        await repository.save(makeFormLink(id: makeID(30)))
        var ending = makeFormLink(id: makeID(31))
        ending.cancelRequestedAt = formsNow
        ending.cancelledAt = formsNow
        await repository.save(ending)
        let viewModel = FormLinksViewModel(formID: makeID(1), links: makeLinks(), clients: repository)
        #expect(!viewModel.hasLoaded)
        await viewModel.load()
        #expect(viewModel.shown.filter { !$0.state.isClosed }.map(\.link.id) == [makeID(30)])
        #expect(viewModel.shown.filter(\.state.isClosed).map(\.link.id) == [makeID(31)])
        #expect(viewModel.shown.allSatisfy { $0.clientName == "Ana" })
        #expect(viewModel.names == [makeID(500): "Ana"])
    }

    @Test("Links that could not be read are unknown: never none, and reading again works")
    func unknownLinks() async throws {
        try await repository.save(makeSkinForm(usedAt: formsNow))
        let closed = FormLinkService(
            vault: VaultService(repository: nil), inbox: FakeInboxRepository(), queue: nil, now: { formsNow }
        )
        let viewModel = FormLinksViewModel(formID: makeID(1), links: closed, clients: repository)
        await viewModel.load()
        #expect(viewModel.failed && !viewModel.hasLoaded)
        let page = makePage(links: closed)
        await page.load()
        #expect(page.linkList.failed && !page.linkList.hasLoaded)

        let open = FormLinksViewModel(formID: makeID(1), links: makeLinks(), clients: repository)
        await open.load()
        #expect(open.hasLoaded && !open.failed && open.shown.isEmpty)
    }
}
