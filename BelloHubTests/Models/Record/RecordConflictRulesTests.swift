//
//  RecordConflictRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D209: a save that replaces a version another device saved meanwhile keeps that version for her to choose.
@Suite("RecordConflictRules")
struct RecordConflictRulesTests {
    private let loaded = UUID()
    private let clientID = UUID()
    private let theirs = UUID()

    private func makeRecord(notes: String?, revision: UUID?, device: String?, id: UUID = UUID(uuidString:
        "00000000-0000-4000-8000-000000000001") ?? UUID()) -> TreatmentRecord {
        var record = TreatmentRecord(
            id: id, clientID: clientID, serviceName: "Glow", createdAt: TestClock.now, status: .draft, notes: notes
        )
        record.saveStamp = RecordSaveStamp(revision: revision, device: device)
        return record
    }

    @Test("Another device's newer version that says something else is replaced only with a copy kept")
    func anotherDevice() {
        let mine = makeRecord(notes: "Peel 20%", revision: loaded, device: "A")
        let stored = makeRecord(notes: "Peel 30%", revision: theirs, device: "B")
        #expect(RecordConflictRules.replacesAnotherDevice(mine, over: stored, device: "A"))
    }

    @Test("Her own last save, the version she loaded, a record with no stamp or the same words are no conflict")
    func noConflict() {
        let mine = makeRecord(notes: "Peel 20%", revision: loaded, device: "A")
        #expect(!RecordConflictRules.replacesAnotherDevice(
            mine, over: makeRecord(notes: "Peel", revision: theirs, device: "A"), device: "A"
        ), "a draft saved as she goes on this device")
        #expect(!RecordConflictRules.replacesAnotherDevice(
            mine, over: makeRecord(notes: "Peel", revision: loaded, device: "B"), device: "A"
        ), "the version she opened")
        #expect(!RecordConflictRules.replacesAnotherDevice(
            makeRecord(notes: "Peel 20%", revision: nil, device: nil),
            over: makeRecord(notes: "Peel", revision: theirs, device: "B"), device: "A"
        ))
        #expect(!RecordConflictRules.replacesAnotherDevice(
            mine, over: makeRecord(notes: "Peel 20%", revision: theirs, device: "B"), device: "A"
        ))
    }

    @Test("The differences list what the other version says, and taking it gives the other's words")
    func differencesAndTaking() {
        var mine = makeRecord(notes: "Peel 20%", revision: loaded, device: "A")
        mine.reaction = "None"
        var other = makeRecord(notes: "Peel 30%", revision: theirs, device: "B")
        other.aftercare = "SPF 50"
        let differences = RecordConflictRules.differences(mine: mine, other: other)
        #expect(differences.map(\.field.fieldKey) == ["notes", "reaction", "aftercare"])
        #expect(differences.map(\.other) == ["Peel 30%", nil, "SPF 50"])

        let taken = RecordConflictRules.takingOther(other, in: mine)
        #expect(taken.notes == "Peel 30%" && taken.reaction == nil && taken.aftercare == "SPF 50")
        #expect(taken.id == mine.id)
        #expect(RecordConflictRules.differences(mine: taken, other: other).isEmpty)
    }

    @Test("The stamp is bookkeeping: two records that say the same are equal")
    func stampIsNotContent() {
        #expect(makeRecord(notes: "A", revision: loaded, device: "A") == makeRecord(notes: "A", revision: theirs,
                                                                                     device: "B"))
    }
}
