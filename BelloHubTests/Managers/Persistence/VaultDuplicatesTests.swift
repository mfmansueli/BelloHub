//
//  VaultDuplicatesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The owner's two iPhones (2026-12-07) each read a different copy of the same booking setup: one said "teste", the
/// other "mariabonita". Every device now reads the same one.
@Suite("VaultDuplicates")
struct VaultDuplicatesTests {
    private let id = BookingSetup.singletonID

    private func copy(_ textKey: String, minutesAgo: Double) -> VaultItem {
        let at = TestClock.now.addingTimeInterval(-minutesAgo * 60)
        let item = VaultItem(id: id, kindRaw: VaultKind.bookingSetup.rawValue, createdAt: at, updatedAt: at)
        item.textKey = textKey
        return item
    }

    @Test("The newest copy is the record, whatever order the store gives them in")
    func newest() {
        let older = copy("teste", minutesAgo: 30)
        let newer = copy("mariabonita", minutesAgo: 1)
        #expect(VaultDuplicates.newestReadable([older, newer]) { _ in true }?.textKey == "mariabonita")
        #expect(VaultDuplicates.newestReadable([newer, older]) { _ in true }?.textKey == "mariabonita")
    }

    @Test("A newer copy this key does not open never hides the one it opens; with none readable, the newest")
    func newestReadable() {
        let older = copy("teste", minutesAgo: 30)
        let sealedElsewhere = copy("other-key", minutesAgo: 1)
        let opens: (VaultItem) -> Bool = { $0.textKey != "other-key" }
        #expect(VaultDuplicates.newestReadable([sealedElsewhere, older], opens: opens)?.textKey == "teste")
        #expect(VaultDuplicates.newestReadable([sealedElsewhere]) { _ in false }?.textKey == "other-key")
        #expect(VaultDuplicates.newestReadable([], opens: opens) == nil)
    }
}
