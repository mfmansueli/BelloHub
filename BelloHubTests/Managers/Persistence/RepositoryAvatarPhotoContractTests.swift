//
//  RepositoryAvatarPhotoContractTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// PHOTO-1: the avatar photos behave the same in both vaults: one per owner, replaced and removed whole, gone with
/// the client and with the account, and moved by a merge only when the kept client has none.
@Suite("Repository contract: avatar photos", .serialized)
struct RepositoryAvatarPhotoContractTests {
    private let fixture = ContractFixture()

    private func makeData(_ marker: UInt8) -> PhotoData {
        PhotoData(image: Data([marker, 1, 2, 3]), thumbnail: Data([marker, 9]))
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

        try await repository.mergeClient(keeping: kept.id, merging: merged.id)
        #expect(try await repository.avatarPhotoData(ownerID: kept.id) == makeData(1))
        #expect(try await repository.avatarPhotoData(ownerID: merged.id) == nil)

        try await repository.saveAvatarPhoto(ownerID: third.id, data: makeData(2))
        try await repository.mergeClient(keeping: kept.id, merging: third.id)
        #expect(try await repository.avatarPhotoData(ownerID: kept.id) == makeData(1), "her own photo wins")
        #expect(try await repository.allAvatarPhotos().map(\.ownerID) == [kept.id])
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
