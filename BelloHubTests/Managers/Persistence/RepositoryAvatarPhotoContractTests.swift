//
//  RepositoryAvatarPhotoContractTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Foundation
import Testing

/// PHOTO-1: the avatar photos behave the same in both vaults: one per owner, replaced and removed whole, gone with
/// the client and with the account, and moved by a merge only when the kept client has none. PHOTO-2: the whole photo
/// kept beside a square follows it in every one of those (`AvatarPhotoOriginal`).
@Suite("Repository contract: avatar photos", .serialized)
struct RepositoryAvatarPhotoContractTests {
    private let fixture = ContractFixture()

    private func makeData(_ marker: UInt8) -> PhotoData {
        PhotoData(image: Data([marker, 1, 2, 3]), thumbnail: Data([marker, 9]))
    }

    private func makeOriginal(_ marker: UInt8, crop: CGRect = CGRect(x: 0.2, y: 0, width: 0.6, height: 1))
        -> AvatarPhotoOriginal {
        AvatarPhotoOriginal(image: Data([marker, 7, 7, 7, 7]), crop: crop)
    }

    /// Saves a photo framed from a kept original, as the Move and scale step does.
    @discardableResult
    private func saveFramed(
        _ marker: UInt8, owner: UUID, in repository: any ClientRecordRepository
    ) async throws -> AvatarPhoto {
        try await repository.saveAvatarPhoto(
            ownerID: owner, data: makeData(marker), original: .replace(makeOriginal(marker))
        )
    }

    @Test("A photo is saved, read back, replaced by a newer one and removed", arguments: RepositoryFlavor.allCases)
    func saveReplaceRemove(flavor: RepositoryFlavor) async throws {
        let (repository, client) = try fixture.seeded(flavor)
        try await repository.save(client)
        #expect(try await repository.avatarPhotoData(ownerID: client.id) == nil)

        let first = try await repository.saveAvatarPhoto(ownerID: client.id, data: makeData(1))
        #expect(try await repository.avatarPhotoData(ownerID: client.id) == makeData(1))
        #expect(try await repository.avatarThumbnail(ownerID: client.id) == makeData(1).thumbnail)

        fixture.clock.advance(by: 60)
        let second = try await repository.saveAvatarPhoto(ownerID: client.id, data: makeData(2))
        #expect(second.id != first.id, "a new photo is a new id, so the screens know it changed")
        #expect(try await repository.allAvatarPhotos() == [second])
        #expect(try await repository.avatarPhotoData(ownerID: client.id) == makeData(2))

        try await repository.deleteAvatarPhoto(ownerID: client.id)
        #expect(try await repository.allAvatarPhotos().isEmpty)
        #expect(try await repository.avatarThumbnail(ownerID: client.id) == nil)
        try await repository.deleteAvatarPhoto(ownerID: client.id)
    }

    @Test("Deleting a client deletes her photo and leaves the others", arguments: RepositoryFlavor.allCases)
    func goesWithTheClient(flavor: RepositoryFlavor) async throws {
        let (repository, client) = try fixture.seeded(flavor)
        let other = Client(name: "Bia", createdAt: fixture.clock.now)
        let herProfileID = UUID()
        try await repository.save(client)
        try await repository.save(other)
        try await repository.saveAvatarPhoto(ownerID: client.id, data: makeData(1))
        try await repository.saveAvatarPhoto(ownerID: other.id, data: makeData(2))
        try await repository.saveAvatarPhoto(ownerID: herProfileID, data: makeData(3))

        try await repository.deleteClient(id: client.id)

        #expect(try await repository.avatarPhotoData(ownerID: client.id) == nil)
        #expect(try await repository.avatarPhotoData(ownerID: other.id) == makeData(2))
        #expect(try await repository.avatarPhotoData(ownerID: herProfileID) == makeData(3))
    }

    @Test("Deleting the account deletes every photo, hers too", arguments: RepositoryFlavor.allCases)
    func goesWithTheAccount(flavor: RepositoryFlavor) async throws {
        let (repository, client) = try fixture.seeded(flavor)
        try await repository.save(client)
        try await repository.saveAvatarPhoto(ownerID: client.id, data: makeData(1))
        try await repository.saveAvatarPhoto(ownerID: UUID(), data: makeData(2))

        try await repository.wipeEverything(.accountDeleted)

        #expect(try await repository.allAvatarPhotos().isEmpty)
        #expect(try await repository.avatarPhotoData(ownerID: client.id) == nil)
    }

    @Test("A merge moves the merged client's photo only when the kept client has none",
          arguments: RepositoryFlavor.allCases)
    func merge(flavor: RepositoryFlavor) async throws {
        let (repository, kept) = try fixture.seeded(flavor)
        let merged = Client(name: "Ana C.", createdAt: fixture.clock.now)
        let third = Client(name: "Ana Costa", createdAt: fixture.clock.now)
        for client in [kept, merged, third] { try await repository.save(client) }
        try await repository.saveAvatarPhoto(ownerID: merged.id, data: makeData(1))

        _ = try await repository.mergeClient(keeping: kept.id, merging: merged.id, takingFromMerged: [])
        #expect(try await repository.avatarPhotoData(ownerID: kept.id) == makeData(1))
        #expect(try await repository.avatarPhotoData(ownerID: merged.id) == nil)

        try await repository.saveAvatarPhoto(ownerID: third.id, data: makeData(2))
        _ = try await repository.mergeClient(keeping: kept.id, merging: third.id, takingFromMerged: [])
        #expect(try await repository.avatarPhotoData(ownerID: kept.id) == makeData(1), "her own photo wins")
        #expect(try await repository.allAvatarPhotos().map(\.ownerID) == [kept.id])
    }

    @Test("The whole photo is kept beside its square, stays when she reframes it, goes with a photo saved without one",
          arguments: RepositoryFlavor.allCases)
    func originalFollowsTheSquare(flavor: RepositoryFlavor) async throws {
        let (repository, client) = try fixture.seeded(flavor)
        try await repository.save(client)
        #expect(try await repository.avatarPhotoOriginal(ownerID: client.id) == nil)

        try await saveFramed(1, owner: client.id, in: repository)
        #expect(try await repository.avatarPhotoOriginal(ownerID: client.id) == makeOriginal(1))

        let reframed = CGRect(x: 0.4, y: 0.1, width: 0.3, height: 0.5)
        fixture.clock.advance(by: 60)
        try await repository.saveAvatarPhoto(ownerID: client.id, data: makeData(2), original: .keep(crop: reframed))
        #expect(try await repository.avatarPhotoData(ownerID: client.id) == makeData(2))
        #expect(try await repository.avatarPhotoOriginal(ownerID: client.id) == makeOriginal(1, crop: reframed),
                "the same photo, only the square moved")

        fixture.clock.advance(by: 60)
        try await repository.saveAvatarPhoto(ownerID: client.id, data: makeData(3))
        #expect(try await repository.avatarPhotoOriginal(ownerID: client.id) == nil, "it was not this square's photo")
        fixture.clock.advance(by: 60)
        try await repository.saveAvatarPhoto(ownerID: client.id, data: makeData(4), original: .keep(crop: reframed))
        #expect(try await repository.avatarPhotoOriginal(ownerID: client.id) == nil, "nothing to keep, none kept")
    }

    @Test("Removing the photo removes its original too; so do deleting the client and the account",
          arguments: RepositoryFlavor.allCases)
    func originalIsDeletedWithTheSquare(flavor: RepositoryFlavor) async throws {
        let (repository, client) = try fixture.seeded(flavor)
        let other = Client(name: "Bia", createdAt: fixture.clock.now)
        let herProfileID = UUID()
        try await repository.save(client)
        try await repository.save(other)
        try await saveFramed(1, owner: client.id, in: repository)
        try await saveFramed(2, owner: other.id, in: repository)
        try await saveFramed(3, owner: herProfileID, in: repository)

        try await repository.deleteAvatarPhoto(ownerID: herProfileID)
        #expect(try await repository.avatarPhotoOriginal(ownerID: herProfileID) == nil)
        try await repository.saveAvatarPhoto(ownerID: herProfileID, data: makeData(3), original: .keep(crop: .zero))
        #expect(try await repository.avatarPhotoOriginal(ownerID: herProfileID) == nil, "the removed one never returns")

        try await repository.deleteClient(id: client.id)
        #expect(try await repository.avatarPhotoOriginal(ownerID: client.id) == nil)
        #expect(try await repository.avatarPhotoOriginal(ownerID: other.id) == makeOriginal(2))

        try await repository.wipeEverything(.accountDeleted)
        #expect(try await repository.avatarPhotoOriginal(ownerID: other.id) == nil)
        try await repository.saveAvatarPhoto(ownerID: other.id, data: makeData(5), original: .keep(crop: .zero))
        #expect(try await repository.avatarPhotoOriginal(ownerID: other.id) == nil, "nothing was left behind")
    }

    @Test("A merge moves the original with the photo, and drops it when the kept client's own photo wins",
          arguments: RepositoryFlavor.allCases)
    func originalMergesWithTheSquare(flavor: RepositoryFlavor) async throws {
        let (repository, kept) = try fixture.seeded(flavor)
        let merged = Client(name: "Ana C.", createdAt: fixture.clock.now)
        let third = Client(name: "Ana Costa", createdAt: fixture.clock.now)
        for client in [kept, merged, third] { try await repository.save(client) }
        try await saveFramed(1, owner: merged.id, in: repository)

        _ = try await repository.mergeClient(keeping: kept.id, merging: merged.id, takingFromMerged: [])
        #expect(try await repository.avatarPhotoOriginal(ownerID: kept.id) == makeOriginal(1))
        #expect(try await repository.avatarPhotoOriginal(ownerID: merged.id) == nil)

        try await saveFramed(2, owner: third.id, in: repository)
        _ = try await repository.mergeClient(keeping: kept.id, merging: third.id, takingFromMerged: [])
        #expect(try await repository.avatarPhotoOriginal(ownerID: kept.id) == makeOriginal(1), "her own photo wins")
        #expect(try await repository.avatarPhotoOriginal(ownerID: third.id) == nil)
        try await repository.saveAvatarPhoto(ownerID: third.id, data: makeData(9), original: .keep(crop: .zero))
        #expect(try await repository.avatarPhotoOriginal(ownerID: third.id) == nil, "the merged one went")
    }

    @Test("The stream says who has a photo after each change", arguments: RepositoryFlavor.allCases)
    func stream(flavor: RepositoryFlavor) async throws {
        let (repository, client) = try fixture.seeded(flavor)
        try await repository.save(client)
        var updates = repository.avatarPhotos().makeAsyncIterator()
        #expect(await updates.next()?.isEmpty == true)

        let photo = try await repository.saveAvatarPhoto(ownerID: client.id, data: makeData(1))

        #expect(await updates.next() == [photo])
    }
}
