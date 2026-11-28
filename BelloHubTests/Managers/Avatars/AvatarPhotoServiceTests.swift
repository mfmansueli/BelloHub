//
//  AvatarPhotoServiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing
import UIKit

@Suite("AvatarPhotoService")
@MainActor
struct AvatarPhotoServiceTests {
    private func makeJPEG(side: Int = 8) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format)
        return renderer.jpegData(withCompressionQuality: 0.8) { context in
            UIColor.systemPink.setFill()
            context.fill(CGRect(x: 0, y: 0, width: side, height: side))
        }
    }

    private func makeService(
        repository: InMemoryClientRecordRepository = InMemoryClientRecordRepository(),
        fails: Bool = false, thumbnailLimit: Int = 150
    ) -> (AvatarPhotoService, InMemoryClientRecordRepository) {
        let service = AvatarPhotoService(
            vault: VaultService(repository: repository), processing: FakePhotoProcessing(fails: fails),
            thumbnailLimit: thumbnailLimit
        )
        return (service, repository)
    }

    @Test("A photo she sets is in the vault and in the circle at once")
    func setPhoto() async throws {
        let (service, repository) = makeService()
        let owner = UUID()

        try await service.setPhoto(makeJPEG(), for: owner)

        #expect(service.hasPhoto(owner))
        #expect(service.thumbnail(for: owner) != nil)
        #expect(!service.isSaving(owner))
        #expect(await repository.avatarPhotoData(ownerID: owner)?.image == makeJPEG())
    }

    @Test("Bytes the pipeline refuses are 'unusable' and nothing is saved")
    func unusable() async {
        let (service, repository) = makeService(fails: true)
        let owner = UUID()

        await #expect(throws: AvatarPhotoFailure.unusable) { try await service.setPhoto(Data([1]), for: owner) }
        #expect(!service.hasPhoto(owner))
        #expect(await repository.allAvatarPhotos().isEmpty)
    }

    @Test("Without the vault nothing is saved or removed, and the failure says which")
    func noVault() async {
        let service = AvatarPhotoService(vault: VaultService(repository: nil), processing: FakePhotoProcessing())

        await #expect(throws: AvatarPhotoFailure.notSaved) { try await service.setPhoto(makeJPEG(), for: UUID()) }
        await #expect(throws: AvatarPhotoFailure.notRemoved) { try await service.removePhoto(for: UUID()) }
    }

    @Test("Removing the photo brings the initials back")
    func remove() async throws {
        let (service, repository) = makeService()
        let owner = UUID()
        try await service.setPhoto(makeJPEG(), for: owner)

        try await service.removePhoto(for: owner)

        #expect(!service.hasPhoto(owner))
        #expect(service.thumbnail(for: owner) == nil)
        #expect(await repository.avatarPhotoData(ownerID: owner) == nil)
    }

    @Test("Listening finds the photos already in the vault, and a thumbnail loads on demand")
    func listening() async throws {
        let repository = InMemoryClientRecordRepository()
        let owner = UUID()
        let photo = await repository.saveAvatarPhoto(owner: owner, jpeg: makeJPEG())
        let (service, _) = makeService(repository: repository)

        service.startListening()
        #expect(await Wait.untilMain { service.version(of: owner) == photo.id })
        #expect(service.thumbnail(for: owner) == nil, "nothing is decrypted until a circle asks")

        await service.loadThumbnail(for: owner)
        #expect(service.thumbnail(for: owner) != nil)
    }

    @Test("A photo removed elsewhere (her other iPhone) leaves the circle")
    func removedElsewhere() async throws {
        let (service, repository) = makeService()
        let owner = UUID()
        service.startListening()
        try await service.setPhoto(makeJPEG(), for: owner)

        await repository.deleteAvatarPhoto(ownerID: owner)

        #expect(await Wait.untilMain { !service.hasPhoto(owner) })
        #expect(service.thumbnail(for: owner) == nil)
    }

    @Test("Stopping (a lock, a sign-out) forgets every photo")
    func stopForgets() async throws {
        let (service, _) = makeService()
        let owner = UUID()
        service.startListening()
        try await service.setPhoto(makeJPEG(), for: owner)

        service.stopListening()

        #expect(!service.hasPhoto(owner))
        #expect(service.thumbnail(for: owner) == nil)
    }

    @Test("Only a bounded number of thumbnails stays in memory, the least recently shown going first")
    func boundedCache() async throws {
        let (service, _) = makeService(thumbnailLimit: 2)
        let owners = [UUID(), UUID(), UUID()]
        for owner in owners { try await service.setPhoto(makeJPEG(), for: owner) }

        #expect(service.thumbnail(for: owners[0]) == nil)
        #expect(service.thumbnail(for: owners[1]) != nil && service.thumbnail(for: owners[2]) != nil)
        #expect(service.hasPhoto(owners[0]), "the photo is still hers; it only reloads when shown")
        await service.loadThumbnail(for: owners[0])
        #expect(service.thumbnail(for: owners[0]) != nil)
    }

    @Test("The stored photo's bytes are read for framing it again; an owner with none has none")
    func photoData() async throws {
        let (service, _) = makeService()
        let owner = UUID()
        try await service.setPhoto(makeJPEG(side: 32), for: owner)

        #expect(await service.photoData(for: owner) == makeJPEG(side: 32))
        #expect(await service.photoData(for: UUID()) == nil)
    }

    @Test("A new photo keeps its whole photo, through the original pipeline, beside the square; a reframe keeps it")
    func keepsTheOriginal() async throws {
        let repository = InMemoryClientRecordRepository()
        let keptMarker = Data("kept-".utf8)
        let service = AvatarPhotoService(
            vault: VaultService(repository: repository), processing: FakePhotoProcessing(),
            originalProcessing: FakePhotoProcessing(marker: keptMarker)
        )
        let owner = UUID()
        let whole = makeJPEG(side: 40)
        let crop = CGRect(x: 0, y: 0, width: 0.5, height: 1)

        try await service.setPhoto(makeJPEG(side: 20), for: owner, original: .replace(AvatarPhotoOriginal(
            image: whole, crop: crop
        )))
        #expect(await service.original(for: owner) == AvatarPhotoOriginal(image: keptMarker + whole, crop: crop))

        let reframed = CGRect(x: 0.5, y: 0, width: 0.5, height: 1)
        try await service.setPhoto(makeJPEG(side: 10), for: owner, original: .keep(crop: reframed))
        #expect(await service.original(for: owner) == AvatarPhotoOriginal(image: keptMarker + whole, crop: reframed),
                "kept as it was, not compressed again")
        #expect(await repository.avatarPhotoData(ownerID: owner)?.image == makeJPEG(side: 10))

        try await service.removePhoto(for: owner)
        #expect(await service.original(for: owner) == nil)
        #expect(await repository.avatarPhotoOriginal(ownerID: owner) == nil, "removed with the square")
    }

    @Test("An original the pipeline cannot read makes the photo unusable, and nothing is saved")
    func unusableOriginal() async {
        let repository = InMemoryClientRecordRepository()
        let service = AvatarPhotoService(
            vault: VaultService(repository: repository), processing: FakePhotoProcessing(),
            originalProcessing: FakePhotoProcessing(fails: true)
        )
        let owner = UUID()
        let original = AvatarOriginalChange.replace(AvatarPhotoOriginal(image: Data([1]), crop: .zero))

        await #expect(throws: AvatarPhotoFailure.unusable) {
            try await service.setPhoto(makeJPEG(), for: owner, original: original)
        }
        #expect(await repository.allAvatarPhotos().isEmpty)
    }

    @Test("A large circle gets the full photo scaled to its size")
    func largeImage() async throws {
        let (service, _) = makeService()
        let owner = UUID()
        try await service.setPhoto(makeJPEG(side: 64), for: owner)

        #expect(await service.image(for: owner, maxPixelSide: 16) != nil)
        #expect(await service.image(for: UUID()) == nil)
    }
}

private extension InMemoryClientRecordRepository {
    func saveAvatarPhoto(owner: UUID, jpeg: Data) -> AvatarPhoto {
        saveAvatarPhoto(ownerID: owner, data: PhotoData(image: jpeg, thumbnail: jpeg))
    }
}
