//
//  AvatarPhotoRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("AvatarPhotoRules")
struct AvatarPhotoRulesTests {
    private func makePhoto(owner: UUID, at seconds: TimeInterval, id: UUID = UUID()) -> AvatarPhoto {
        AvatarPhoto(id: id, ownerID: owner, updatedAt: Date(timeIntervalSince1970: seconds))
    }

    @Test("Two photos for one owner (two iPhones apart) leave the newest")
    func newestWins() {
        let owner = UUID()
        let older = makePhoto(owner: owner, at: 10)
        let newer = makePhoto(owner: owner, at: 20)
        let other = makePhoto(owner: UUID(), at: 5)

        let kept = AvatarPhotoRules.newestPerOwner([newer, other, older])

        #expect(kept.count == 2)
        #expect(kept.contains(newer) && kept.contains(other) && !kept.contains(older))
    }

    @Test("A tie on the time is broken by the id, so every iPhone keeps the same photo")
    func tieBreak() throws {
        let owner = UUID()
        let lowID = try #require(UUID(uuidString: "00000000-0000-0000-0000-000000000001"))
        let highID = try #require(UUID(uuidString: "FFFFFFFF-0000-0000-0000-000000000001"))
        let low = makePhoto(owner: owner, at: 10, id: lowID)
        let high = makePhoto(owner: owner, at: 10, id: highID)

        #expect(AvatarPhotoRules.newestPerOwner([low, high]) == [high])
        #expect(AvatarPhotoRules.newestPerOwner([high, low]) == [high])
    }
}
