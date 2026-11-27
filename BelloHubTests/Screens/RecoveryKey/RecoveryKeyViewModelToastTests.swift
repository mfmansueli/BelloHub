//
//  RecoveryKeyViewModelToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Save to Files of the backup key (docs/plans/toasts.md S56): a file that could not be written used to leave the row
/// greyed out with no word. The words themselves are never in a toast.
@MainActor
@Suite("RecoveryKeyViewModel toasts")
struct RecoveryKeyViewModelToastTests {
    private struct Failure: Error {}

    private func makeModel(
        probe: SettingsToastProbe, failsWrite: Bool
    ) throws -> RecoveryKeyViewModel {
        let manager = KeyManager(store: InMemoryKeyStore(seed: VaultVectors.entropy))
        try manager.prepare(createIfMissing: false)
        let service = RecoveryKeyService(keyManager: manager, biometrics: FakeBiometrics([.success]))
        return RecoveryKeyViewModel(
            service: service, printer: FakeDocumentPrinter(), businessName: "Glow Studio", toasts: probe.service,
            writeFile: { data, name in
                if failsWrite { throw Failure() }
                return try ProtectedTemporaryFile.write(data, named: name)
            }
        )
    }

    @Test("A file that cannot be written says Couldn't prepare the file, and only that")
    func failedFileToasts() async throws {
        let probe = SettingsToastProbe()
        let model = try makeModel(probe: probe, failsWrite: true)
        await model.revealAsync()

        #expect(model.prepareFile(locale: Locale(identifier: "en")) == nil)

        #expect(probe.kind == .problem && probe.message == RecoveryKeyViewModel.fileFailedText)
        #expect(probe.actionTitle == nil)
        #expect(probe.spoken == [RecoveryKeyViewModel.fileFailedText])
    }

    @Test("A file written says nothing: the share sheet is the result")
    func writtenFileIsQuiet() async throws {
        let probe = SettingsToastProbe()
        let model = try makeModel(probe: probe, failsWrite: false)
        await model.revealAsync()

        #expect(model.prepareFile(locale: Locale(identifier: "en")) != nil)
        #expect(probe.current == nil && probe.spoken.isEmpty)
        model.clear()
    }
}
