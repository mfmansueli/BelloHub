//
//  PhotoViewerTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// CLI-09, WORK-11: the photo viewer pages through what she saw, shares any of them
/// with no consent asked (D143m), and deletes the shared file when the sheet closes.
@MainActor
@Suite("Photo viewer", .serialized)
struct PhotoViewerTests {
    private func makePhoto(clientID: UUID, kind: PhotoKind = .before, visibility: PhotoVisibility = .professionalOnly,
                           takenAt: Date = TestClock.now) -> Photo {
        Photo(id: UUID(), clientID: clientID, recordID: nil, takenAt: takenAt, kind: kind, visibility: visibility)
    }

    private func makeModel(
        _ world: ClientsWorld, photo: Photo, permission: FakePostPermissionStore = FakePostPermissionStore()
    ) -> PhotoViewerViewModel {
        PhotoViewerViewModel(
            request: PhotoViewerRequest(clientID: photo.clientID, photos: [photo], start: photo), vault: world.vault,
            permission: permission
        )
    }

    @Test("Rules: order kept, missing photos left out, the shared file's name says only the kind")
    func rules() {
        let clientID = UUID()
        let first = makePhoto(clientID: clientID)
        let second = makePhoto(clientID: clientID, kind: .after, visibility: .shareWithClient)
        #expect(PhotoViewerRules.ordered([second.id, UUID(), first.id], from: [first, second]) == [second, first])
        #expect(PhotoViewerRules.shareFileName(second) == "after.jpg")
        #expect(PhotoViewerRules.clampedScale(9) == 4 && PhotoViewerRules.clampedScale(0.3) == 1)
        #expect(PhotoViewerRules.toggledScale(1) == 2 && PhotoViewerRules.toggledScale(3) == 1)
    }

    @Test("A private photo is shared with no consent on record and no tick, and it stays private (D143m)")
    func sharesWithoutConsent() async throws {
        let world = try await ClientsWorld.make()
        let client = makeClient(name: "Ana Costa")
        _ = try await world.repository.save(client)
        let photo = makePhoto(clientID: client.id)
        try await world.repository.save(photo, data: PhotoData(image: Data([1, 2]), thumbnail: Data([1])))
        let model = makeModel(world, photo: photo)
        await model.loadAsync()

        #expect(model.phase == .loaded && model.current?.id == photo.id && !model.hasPermission)
        await model.shareAsync(photo)
        #expect(model.sharing != nil)
        model.shareFinished()
        #expect(try await world.repository.photos(for: client.id) == [photo])
    }

    @Test("The permission tick is remembered, and the viewer opens on the remembered value")
    func permission() async throws {
        let world = try await ClientsWorld.make()
        let store = FakePostPermissionStore()
        let photo = makePhoto(clientID: UUID())
        let model = makeModel(world, photo: photo, permission: store)

        model.setPermission(true)

        #expect(model.hasPermission && store.isConfirmed())
        #expect(makeModel(world, photo: photo, permission: store).hasPermission)
        model.setPermission(false)
        #expect(!model.hasPermission && !store.isConfirmed())
    }

    @Test("A shared photo goes into a protected temporary file that is gone once the sheet closes")
    func shareDeletesTheFile() async throws {
        let world = try await ClientsWorld.make()
        let client = makeClient(name: "Ana Costa")
        _ = try await world.repository.save(client)
        let photo = makePhoto(clientID: client.id, visibility: .shareWithClient)
        try await world.repository.save(photo, data: PhotoData(image: Data([1, 2, 3]), thumbnail: Data([1])))
        let model = makeModel(world, photo: photo)
        await model.loadAsync()

        await model.shareAsync(photo)
        let url = try #require(model.sharing?.url)
        #expect(url.lastPathComponent == "before.jpg")
        #expect(FileManager.default.fileExists(atPath: url.path))
        model.shareFinished()
        #expect(model.sharing == nil)
        #expect(!FileManager.default.fileExists(atPath: url.path))
    }

    @Test("Who can see a photo is hers to choose with no consent on record, saved and shown at once (D143m)",
          arguments: [PhotoVisibility.shareWithClient, .portfolio])
    func visibilityChange(visibility: PhotoVisibility) async throws {
        let world = try await ClientsWorld.make()
        let client = makeClient(name: "Ana Costa")
        _ = try await world.repository.save(client)
        let photo = makePhoto(clientID: client.id)
        try await world.repository.save(photo, data: PhotoData(image: Data([1, 2]), thumbnail: Data([1])))
        let model = makeModel(world, photo: photo)
        await model.loadAsync()

        await model.setVisibilityAsync(visibility, of: photo)
        #expect(model.current?.visibility == visibility)
        let stored = try #require(try await world.repository.photos(for: client.id).first)
        #expect(stored.visibility == visibility)
    }
}
