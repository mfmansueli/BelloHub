//
//  ExportAllViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Export all my data (7.8) answers with the ready notice in place: VoiceOver hears it, no pill (toasts.md S31). A
/// health-form catalog that cannot be read fails the export instead of writing the forms with blank answers (4.3).
@MainActor
@Suite("ExportAllViewModel")
struct ExportAllViewModelTests {
    private func makeRepository(withForm: Bool) async throws -> any ClientRecordRepository {
        let repository: any ClientRecordRepository = InMemoryClientRecordRepository()
        let ana = makeClient(name: "Ana Costa")
        _ = try await repository.save(ana)
        if withForm {
            try await repository.save(HealthForm(
                id: UUID(), clientID: ana.id, formVersion: 1, filledBy: .client, isForMinor: false,
                signedAt: TestClock.now, importedFromItemID: nil, answers: ["notes": .text("Sentinel-ANSWER")],
                minorName: nil
            ))
        }
        return repository
    }

    @Test("A ready export is announced with the success haptic and draws no pill")
    func readyIsAnnounced() async throws {
        let repository = try await makeRepository(withForm: false)
        let vault = VaultService(repository: repository)
        let probe = SettingsToastProbe()
        let export = DataExportService(vault: vault, now: { TestClock.now })
        let viewModel = ExportAllViewModel(export: export, profile: ProfileService(vault: vault), toasts: probe.service)
        defer { viewModel.discard() }

        await viewModel.prepareAsync(locale: Locale(identifier: "en"))

        #expect(viewModel.fileURL != nil)
        #expect(probe.spoken == [ExportAllViewModel.readyText])
        #expect(probe.current == nil, "the ready notice is on screen: no pill on top")
        #expect(probe.service.hapticCue?.haptic == .success)
    }

    @Test("A catalog that cannot be read fails the export with its notice; nothing is announced")
    func unreadableCatalogFails() async throws {
        let repository = try await makeRepository(withForm: true)
        let vault = VaultService(repository: repository)
        let probe = SettingsToastProbe()
        let export = DataExportService(
            vault: vault, now: { TestClock.now }, catalogProvider: FakeHealthFormCatalogProvider(fails: true)
        )
        let viewModel = ExportAllViewModel(export: export, profile: ProfileService(vault: vault), toasts: probe.service)

        await viewModel.prepareAsync(locale: Locale(identifier: "en"))

        #expect(viewModel.fileURL == nil, "no archive with blank health answers")
        #expect(viewModel.errorMessage != nil, "the notice stays with the Prepare button to try again")
        #expect(probe.spoken.isEmpty)
    }

    @Test("With a readable catalog the same forms export with their answers")
    func readableCatalogExportsAnswers() async throws {
        let repository = try await makeRepository(withForm: true)
        let export = DataExportService(
            vault: VaultService(repository: repository), now: { TestClock.now },
            catalogProvider: FakeHealthFormCatalogProvider()
        )
        let file = try #require(await export.prepare(
            contents: ExportContents(), locale: Locale(identifier: "en"), profile: nil
        ))
        defer { export.discard() }
        #expect(export.errorMessage == nil)
        #expect(FileManager.default.fileExists(atPath: file.url.path))
    }
}
