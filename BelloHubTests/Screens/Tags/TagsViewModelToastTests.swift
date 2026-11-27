//
//  TagsViewModelToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The Tags results (docs/plans/toasts.md S63): the sheet closes on save and a deleted row just goes, so a toast says
/// it; a delete is confirmed first, so it has no Undo.
@MainActor
@Suite("TagsViewModel toasts")
struct TagsViewModelToastTests {
    private struct Rig {
        let model: TagsViewModel
        let repository: FakeBusinessRepository
        let probe: SettingsToastProbe
    }

    private func makeRig() async -> Rig {
        let repository = FakeBusinessRepository()
        await repository.seed(TagsRecordFixtures.result())
        let profile = ProfileService(repository: repository)
        await profile.load()
        let probe = SettingsToastProbe()
        let model = TagsViewModel(profile: profile, clients: InMemoryClientRecordRepository(), toasts: probe.service)
        await model.loadAsync()
        return Rig(model: model, repository: repository, probe: probe)
    }

    @Test("A new or renamed tag says Tag saved")
    func saveToasts() async throws {
        let rig = await makeRig()

        #expect(await rig.model.save(name: "Bridal", color: .sage, editing: nil))
        #expect(rig.probe.kind == .done && rig.probe.message == TagsToast.saved.message)
        #expect(rig.probe.actionTitle == nil)

        let bridal = try #require(rig.model.tags.first { $0.name == "Bridal" })
        rig.probe.service.dismiss()
        #expect(await rig.model.save(name: "Bride", color: .rose, editing: bridal))
        #expect(rig.probe.message == TagsToast.saved.message)
    }

    @Test("A deleted tag says Tag deleted, with no Undo")
    func deleteToasts() async throws {
        let rig = await makeRig()
        let first = try #require(rig.model.tags.first)

        #expect(await rig.model.delete(first))

        #expect(rig.probe.kind == .done && rig.probe.message == TagsToast.deleted.message)
        #expect(rig.probe.actionTitle == nil)
    }

    @Test("A refused save or delete raises no toast; the sheet's notice says it")
    func failuresRaiseNoToast() async throws {
        let rig = await makeRig()
        let first = try #require(rig.model.tags.first)
        await rig.repository.setFailsWrites(true)

        let saved = await rig.model.save(name: "Bridal", color: .sage, editing: nil)
        let deleted = await rig.model.delete(first)

        #expect(!saved && !deleted && rig.probe.current == nil)
        #expect(rig.model.saveErrorMessage != nil)
    }
}
