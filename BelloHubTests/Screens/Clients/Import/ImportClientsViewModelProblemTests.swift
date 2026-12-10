//
//  ImportClientsViewModelProblemTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// What the import does when her list or the save fails (owner's iPhone, 2026-12-07: "Could not save the import, check
/// your iPhone's storage" on an iPhone with plenty of storage, under "Duplicates couldn't be checked yet").
@MainActor
@Suite("ImportClientsViewModel problems")
struct ImportClientsViewModelProblemTests {
    private func makeContact(_ name: String, phone: String) -> ImportCandidate {
        ImportViewModelRig.makeContact(name, phone: phone)
    }

    private func makeRig() throws -> ImportViewModelRig {
        try ImportViewModelRig(contacts: [
            makeContact("Ana", phone: "+5511900000001"), makeContact("Bia", phone: "+5511900000002")
        ], hasPlan: true)
    }

    @Test("A list this iPhone's key cannot open is said on the choice step, and Import saves nobody")
    func listUnreadable() async throws {
        let rig = try makeRig()
        rig.registrar.known = nil
        rig.registrar.knownError = VaultRepositoryError.unreadable

        await rig.model.pickContacts()
        #expect(rig.model.problem == .listUnreadable)

        await rig.model.importSelected()

        #expect(rig.model.problem == .listUnreadable)
        #expect(rig.registrar.imported.isEmpty, "nobody is saved against a list that cannot be checked")
        #expect(rig.model.step == .choose)
        #expect(rig.model.selection.count == 2, "her choice stays")
        #expect(!rig.model.isWorking)
    }

    @Test("A list that could not be read for a moment is read again on Import, and the import goes through")
    func listReadAgain() async throws {
        let rig = try makeRig()
        rig.registrar.known = nil
        rig.registrar.knownError = VaultError.locked

        await rig.model.pickContacts()
        #expect(rig.model.problem == nil, "a passing failure says nothing before Import")

        rig.registrar.known = []
        rig.registrar.importResult = ClientImportResult(registered: 2, duplicates: 0, malformed: 0, blocked: 0)
        await rig.model.importSelected()

        #expect(rig.registrar.knownReads == 2)
        #expect(rig.registrar.imported.count == 1)
        #expect(rig.model.step == .result)
        #expect(rig.model.problem == nil)
    }

    @Test("A list read again on Import marks who is already in it")
    func listReadAgainMarksDuplicates() async throws {
        let rig = try makeRig()
        rig.registrar.known = nil
        rig.registrar.knownError = VaultError.locked
        await rig.model.pickContacts()
        let ana = try #require(rig.model.readyEntries.first { $0.displayName == "Ana" })
        #expect(!rig.model.isAlreadyInList(ana))

        rig.registrar.known = [Client(name: "Ana Costa", phoneE164: "+5511900000001", createdAt: TestClock.now)]
        rig.registrar.importError = VaultError.locked
        await rig.model.importSelected()

        #expect(rig.model.isAlreadyInList(ana))
        #expect(rig.model.plan.alreadyInList == 1)
    }

    @Test("A save that fails for another reason asks her to try again, never to check her storage")
    func saveFailed() async throws {
        let rig = try makeRig()
        await rig.model.pickContacts()
        rig.registrar.importError = VaultError.locked

        await rig.model.importSelected()

        #expect(rig.model.problem == .saveFailed)
        #expect(rig.model.step == .choose)
    }

    @Test("A full iPhone says so")
    func storageFull() async throws {
        let rig = try makeRig()
        await rig.model.pickContacts()
        rig.registrar.importError = CocoaError(.fileWriteOutOfSpace)

        await rig.model.importSelected()

        #expect(rig.model.problem == .storageFull)
    }
}
