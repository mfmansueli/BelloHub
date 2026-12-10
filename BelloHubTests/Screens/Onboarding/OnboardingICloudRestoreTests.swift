//
//  OnboardingICloudRestoreTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D102: a returning professional on a new iPhone set up without a backup. While the vault syncs, About you waits for
/// her records from iCloud and, once her profile has arrived, opens her workspace instead of setting up a new one.
@MainActor
@Suite("Onboarding records from iCloud")
struct OnboardingICloudRestoreTests {
    private final class Box {
        var syncs = true
        var finished = 0
    }

    private struct Rig {
        let model: OnboardingViewModel
        let repository: any ClientRecordRepository
        let box: Box
    }

    private func makeRig(returning: Bool = true, syncs: Bool = true) throws -> Rig {
        let repository = InMemoryClientRecordRepository()
        let vault = VaultService(repository: repository)
        let box = Box()
        box.syncs = syncs
        let account = AccountInfo(
            uid: "uid-1", appAccountToken: "token", registrations: .init(count: 4, freeLimit: 10), slug: "maria"
        )
        let model = OnboardingViewModel(
            draft: makeDraft(professions: [], name: "Maria"), catalog: makeSetupCatalog(),
            profile: ProfileService(vault: vault), regions: try RegionCatalog.loadBundled(),
            deviceTimeZoneID: "America/Sao_Paulo", now: { TestClock.now },
            accountCheck: { _, _ in returning ? account : nil },
            iCloudSync: { box.syncs },
            onFinished: { box.finished += 1 }
        )
        return Rig(model: model, repository: repository, box: box)
    }

    private func makeProfile() -> ProfessionalProfile {
        ProfessionalProfile(
            displayName: "Maria Silva", regionCode: "BR", timeZoneID: "America/Sao_Paulo", currencyCode: "BRL",
            appLocaleID: "pt-BR", createdAt: TestClock.now
        )
    }

    @Test("A returning account waits for iCloud, finds her profile when it arrives, and opens it without saving")
    func recordsArrive() async throws {
        let rig = try makeRig()
        await rig.model.checkAccountAsync()
        #expect(rig.model.looksForRecordsInICloud)

        let watching = Task { await rig.model.watchForRecordsFromICloud(every: .milliseconds(20)) }
        try await rig.repository.save(makeProfile())
        #expect(await Wait.untilMain { rig.model.recordsFromICloud })
        await watching.value
        #expect(!rig.model.looksForRecordsInICloud)

        rig.model.openRecordsFromICloud()
        #expect(rig.box.finished == 1)
        #expect(try await rig.repository.profile()?.displayName == "Maria Silva", "nothing was written over it")
    }

    @Test("Records that arrive after About you are found at Finish: nothing is written and About you opens them (D207)")
    func recordsArriveLater() async throws {
        let rig = try makeRig()
        await rig.model.checkAccountAsync()
        try await rig.repository.save(makeProfile())

        await rig.model.finishAsync()

        #expect(rig.model.recordsFromICloud)
        #expect(rig.box.finished == 0)
        #expect(try await rig.repository.profile()?.displayName == "Maria Silva", "nothing was written over it")
        #expect(try await rig.repository.services().isEmpty)
    }

    @Test("Without sync, or for a first day, nothing waits for iCloud and Open does nothing")
    func noWaiting() async throws {
        for (returning, syncs) in [(true, false), (false, true)] {
            let rig = try makeRig(returning: returning, syncs: syncs)
            await rig.model.checkAccountAsync()
            try await rig.repository.save(makeProfile())

            await rig.model.watchForRecordsFromICloud(every: .milliseconds(20))

            #expect(!rig.model.looksForRecordsInICloud)
            #expect(!rig.model.recordsFromICloud)
            rig.model.openRecordsFromICloud()
            #expect(rig.box.finished == 0)
        }
    }

    @Test("When iCloud goes away while it waits, the watch ends and the setup goes on as before")
    func syncStops() async throws {
        let rig = try makeRig()
        await rig.model.checkAccountAsync()
        let watching = Task { await rig.model.watchForRecordsFromICloud(every: .milliseconds(20)) }

        rig.box.syncs = false
        await watching.value

        #expect(!rig.model.recordsFromICloud)
        #expect(!rig.model.looksForRecordsInICloud)
    }
}
