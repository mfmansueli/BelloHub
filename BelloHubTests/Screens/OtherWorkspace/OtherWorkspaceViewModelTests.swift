//
//  OtherWorkspaceViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("OtherWorkspaceViewModel")
struct OtherWorkspaceViewModelTests {
    private struct Rig {
        let model: OtherWorkspaceViewModel
        let repository: InMemoryClientRecordRepository
        let keyStore: InMemoryKeyStore
        let defaults: UserDefaults
        let suite: String
        let erased: ErasedFlag
    }

    @MainActor
    final class ErasedFlag {
        var calls = 0
    }

    private func makeRig(vaultAvailable: Bool = true) async -> Rig {
        let suite = "test.otherWorkspace.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        let repository = InMemoryClientRecordRepository()
        _ = try? await repository.save(makeClient(name: "Ana Costa"))
        defaults.set("pro-a", forKey: DefaultsKey.setupCompletedUserID)
        defaults.set("pro-a", forKey: DefaultsKey.workspaceOwnerUserID)
        let keyStore = InMemoryKeyStore(seed: Data(repeating: 3, count: 16))
        let account = AccountService(
            vault: VaultService(repository: vaultAvailable ? repository : nil),
            keyManager: KeyManager(store: keyStore), keyStore: keyStore, deleter: FakeAccountDeleter(),
            defaults: defaults
        )
        let erased = ErasedFlag()
        let model = OtherWorkspaceViewModel(account: account) { erased.calls += 1 }
        return Rig(
            model: model, repository: repository, keyStore: keyStore, defaults: defaults, suite: suite, erased: erased
        )
    }

    @Test("Erasing empties the vault and the owner flags, keeps the Keychain seed and hands over to the setup")
    func eraseWipesTheWorkspace() async throws {
        let rig = await makeRig()
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }

        rig.model.askToErase()
        #expect(rig.model.isConfirmingErase)
        await rig.model.eraseAsync()

        #expect(await rig.repository.allClients().isEmpty)
        #expect(rig.defaults.string(forKey: DefaultsKey.workspaceOwnerUserID) == nil)
        #expect(rig.defaults.string(forKey: DefaultsKey.setupCompletedUserID) == nil)
        #expect(try rig.keyStore.loadSeed() != nil)
        #expect(rig.erased.calls == 1)
        #expect(rig.model.errorMessage == nil)
    }

    @Test("A vault that cannot be emptied says so and does not hand over")
    func eraseFailure() async {
        let rig = await makeRig(vaultAvailable: false)
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }

        await rig.model.eraseAsync()

        #expect(rig.model.errorMessage != nil)
        #expect(rig.erased.calls == 0)
    }
}
