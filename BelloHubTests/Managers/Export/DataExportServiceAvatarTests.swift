//
//  DataExportServiceAvatarTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// PHOTO-1: Export all data reads the avatar photos, hers and her clients', with the other photos.
@MainActor
@Suite("DataExportService: avatar photos")
struct DataExportServiceAvatarTests {
    @Test("The snapshot holds every avatar photo when photos are asked for, and none otherwise")
    func snapshot() async throws {
        let repository = InMemoryClientRecordRepository()
        let ana = Client(name: "Ana Costa", createdAt: TestClock.now)
        await repository.save(ana)
        let bytes = PhotoData(image: Data([1, 2]), thumbnail: Data([3]))
        await repository.saveAvatarPhoto(ownerID: ana.id, data: bytes)
        await repository.saveAvatarPhoto(ownerID: UUID(), data: bytes)
        let vault = VaultService(repository: repository)

        let withPhotos = try await DataExportService.snapshot(from: vault, includesPhotos: true)
        let without = try await DataExportService.snapshot(from: vault, includesPhotos: false)

        #expect(withPhotos.avatarPhotos.count == 2)
        #expect(withPhotos.avatarPhotos.allSatisfy { $0.data == bytes })
        #expect(without.avatarPhotos.isEmpty)
    }
}
