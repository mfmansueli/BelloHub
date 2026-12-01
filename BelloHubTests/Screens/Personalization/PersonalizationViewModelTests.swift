//
//  PersonalizationViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Archive in Personalization (toasts.md S42): the row leaves the list, "Archived" says it, and Undo puts it back.
@MainActor
@Suite("PersonalizationViewModel")
struct PersonalizationViewModelTests {
    private func makeService() -> OptionCatalogService {
        let repository: any ClientRecordRepository = InMemoryClientRecordRepository(clock: { TestClock.now })
        return OptionCatalogService(vault: VaultService(repository: repository), now: { TestClock.now })
    }

    @Test("Archiving shows Archived with Undo, and Undo restores the option")
    func archiveThenUndo() async throws {
        let options = makeService()
        let option = try await options.add("Lifting", to: .technique)
        let probe = SettingsToastProbe()
        let viewModel = PersonalizationViewModel(options: options, toasts: probe.service)

        await viewModel.archiveAsync(option.id)

        #expect(viewModel.active(in: .technique).isEmpty)
        #expect(viewModel.archived(in: .technique).map(\.id) == [option.id])
        #expect(probe.kind == .done)
        #expect(probe.message == PersonalizationViewModel.archivedText)
        #expect(probe.actionTitle == .undo)

        probe.tapAction()

        #expect(await Wait.untilMain { viewModel.active(in: .technique).map(\.id) == [option.id] })
        #expect(viewModel.archived(in: .technique).isEmpty)
    }

    @Test("Deleting (asked first) takes the option out of both lists and says Deleted, with no Undo")
    func delete() async throws {
        let options = makeService()
        let option = try await options.add("Lifting", to: .technique)
        let archived = try await options.add("Curl C", to: .technique)
        try await options.setArchived(archived.id, true)
        let probe = SettingsToastProbe()
        let viewModel = PersonalizationViewModel(options: options, toasts: probe.service)

        #expect(await viewModel.deleteAsync(option.id))
        #expect(await viewModel.deleteAsync(archived.id))

        #expect(viewModel.active(in: .technique).isEmpty && viewModel.archived(in: .technique).isEmpty)
        #expect(probe.message == PersonalizationViewModel.deletedText)
        #expect(probe.actionTitle == nil)
    }

    @Test("A rename the catalog keeps returns true, and the option reads its new name")
    func renameReturnsResult() async throws {
        let options = makeService()
        let option = try await options.add("Lifitng", to: .technique)
        let viewModel = PersonalizationViewModel(options: options)

        #expect(await viewModel.renameAsync(option.id, to: " Lifting "))
        #expect(viewModel.option(id: option.id)?.name == "Lifting")
    }

    @Test("A duplicate rename says so in the alert and shows no toast")
    func duplicateRename() async throws {
        let options = makeService()
        try await options.add("Lifting", to: .technique)
        let other = try await options.add("Curl C", to: .technique)
        let probe = SettingsToastProbe()
        let viewModel = PersonalizationViewModel(options: options, toasts: probe.service)

        viewModel.rename(other.id, to: "lifting")

        #expect(await Wait.untilMain { viewModel.errorMessage != nil })
        #expect(probe.current == nil)
        #expect(viewModel.names(in: .technique).contains("Curl C"))
    }
}
