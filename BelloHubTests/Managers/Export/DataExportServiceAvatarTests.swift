//
//  DataExportServiceAvatarTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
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
        try await repository.save(ana)
        let bytes = PhotoData(image: Data([1, 2]), thumbnail: Data([3]))
        await repository.saveAvatarPhoto(
            ownerID: ana.id, data: bytes, original: .replace(AvatarPhotoOriginal(image: Data([7]), crop: .zero))
        )
        await repository.saveAvatarPhoto(ownerID: UUID(), data: bytes)
        let vault = VaultService(repository: repository)

        let withPhotos = try await DataExportService.snapshot(from: vault, includesPhotos: true)
        let without = try await DataExportService.snapshot(from: vault, includesPhotos: false)

        #expect(withPhotos.avatarPhotos.count == 2)
        #expect(withPhotos.avatarPhotos.allSatisfy { $0.data == bytes })
        #expect(without.avatarPhotos.isEmpty)
        #expect(withPhotos.avatarOriginals == [ana.id: Data([7])], "the kept original too (PHOTO-2)")
        #expect(without.avatarOriginals.isEmpty)
    }
}
