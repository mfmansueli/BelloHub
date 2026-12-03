//
//  FormSendUnknownTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The send sheet when something is not there or could not be read: it says which, and never goes on with another form
/// or another client.
@MainActor
@Suite("FormSendViewModel, not offered or not read")
struct FormSendUnknownTests {
    /// Whether the client's reading fails, which the test changes.
    @MainActor
    private final class Reading {
        var fails = false
    }

    private let vault = VaultService(repository: InMemoryClientRecordRepository())
    private let forms = FakeFormVersions()
    private let reading = Reading()
    private let ana = makeClient(id: makeID(500), name: "Ana")

    private func makeViewModel(formID: UUID? = nil) async throws -> FormSendViewModel {
        _ = try await #require(vault.repository).save(ana)
        let links = FormLinkService(vault: vault, inbox: FakeInboxRepository(), queue: nil, now: { formsNow })
        links.forms = forms
        return FormSendViewModel(
            clientID: ana.id, formID: formID, links: links, vault: vault, forms: forms,
            locale: Locale(identifier: "en"), clipboard: FakeClipboard(), now: { formsNow },
            clientReader: { [reading] vault, id in
                if reading.fails { throw VaultRepositoryError.unreadable }
                return try await vault.repository?.client(id: id)
            }
        )
    }

    private var other: CustomForm {
        CustomForm(formID: makeID(9), title: "Another", questions: [makeQuestion(10)], createdAt: formsNow)
    }

    @Test("A form that is not offered any more is said, nothing is chosen for her, and she chooses")
    func notOffered() async throws {
        forms.stored = [CustomFormRules.archived(makeSkinForm(), at: formsNow), other]
        let viewModel = try await makeViewModel(formID: makeID(1))
        await viewModel.loadAsync()
        #expect(viewModel.isFormNotOffered && viewModel.selected == nil && !viewModel.canCreateLink)
        #expect(viewModel.visibleChoices.contains { $0.title == "Another" }, "the others show")
        await viewModel.accessChangedAsync()
        #expect(viewModel.selected == nil, "nor when her plan is read again")
        viewModel.select(try #require(viewModel.choices.first { $0.title == "Another" }))
        #expect(!viewModel.isFormNotOffered && viewModel.canCreateLink)
        await viewModel.accessChangedAsync()
        #expect(viewModel.selected?.title == "Another")
    }

    @Test("Her forms not read are an error with Try again, never a form that is not offered")
    func formsNotRead() async throws {
        let stored = forms.stored
        forms.stored = []
        forms.loadError = VaultRepositoryError.unreadable
        let viewModel = try await makeViewModel(formID: makeID(1))
        await viewModel.loadAsync()
        #expect(viewModel.formsFailed && !viewModel.isFormNotOffered && viewModel.selected == nil)
        forms.stored = stored
        forms.loadError = nil
        await viewModel.loadAsync()
        #expect(!viewModel.formsFailed && viewModel.selected?.title == "Skin follow-up" && viewModel.canCreateLink)
    }

    @Test("A client that could not be read is an error with Try again, never gone")
    func clientNotRead() async throws {
        reading.fails = true
        let viewModel = try await makeViewModel(formID: makeID(1))
        await viewModel.loadAsync()
        #expect(viewModel.phase == .failed && !viewModel.canCreateLink)
        reading.fails = false
        await viewModel.loadAsync()
        #expect(viewModel.phase == .choosing && viewModel.client?.name == "Ana")
        #expect(viewModel.selected?.title == "Skin follow-up")
    }

    @Test("A vault that is not open is the same error, also on a link")
    func vaultClosed() async {
        let closed = VaultService(repository: nil)
        let links = FormLinkService(vault: closed, inbox: FakeInboxRepository(), queue: nil, now: { formsNow })
        let viewModel = FormSendViewModel(
            clientID: ana.id, linkID: makeID(30), links: links, vault: closed, forms: forms, now: { formsNow }
        )
        await viewModel.loadAsync()
        #expect(viewModel.phase == .failed)
    }
}
