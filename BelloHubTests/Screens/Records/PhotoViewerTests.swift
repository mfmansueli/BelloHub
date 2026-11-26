//
//  PhotoViewerTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// CLI-09, WORK-11: the photo viewer pages through what she saw, shares only a shared photo with a consent in force,
/// and deletes the shared file when the sheet closes.
@MainActor
@Suite("Photo viewer", .serialized)
struct PhotoViewerTests {
    private func makePhoto(clientID: UUID, kind: PhotoKind = .before, visibility: PhotoVisibility = .professionalOnly,
                           takenAt: Date = TestClock.now) -> Photo {
        Photo(id: UUID(), clientID: clientID, recordID: nil, takenAt: takenAt, kind: kind, visibility: visibility)
    }

    @Test("Rules: order kept, missing photos left out, sharing needs a shared photo and a consent")
    func rules() {
        let clientID = UUID()
        let first = makePhoto(clientID: clientID)
        let second = makePhoto(clientID: clientID, kind: .after, visibility: .shareWithClient)
        #expect(PhotoViewerRules.ordered([second.id, UUID(), first.id], from: [first, second]) == [second, first])
        #expect(!PhotoViewerRules.canShare(first, hasConsent: true))
        #expect(!PhotoViewerRules.canShare(second, hasConsent: false))
        #expect(PhotoViewerRules.canShare(second, hasConsent: true))
        #expect(PhotoViewerRules.shareFileName(second) == "after.jpg")
        #expect(PhotoViewerRules.clampedScale(9) == 4 && PhotoViewerRules.clampedScale(0.3) == 1)
        #expect(PhotoViewerRules.toggledScale(1) == 2 && PhotoViewerRules.toggledScale(3) == 1)
    }

    @Test("Without a consent nothing can be shared and only Only me is offered")
    func noConsent() async throws {
        let world = try await ClientsWorld.make()
        let client = makeClient(name: "Ana Costa")
        _ = try await world.repository.save(client)
        let photo = makePhoto(clientID: client.id)
        try await world.repository.save(photo, data: PhotoData(image: Data([1, 2]), thumbnail: Data([1])))
        let model = PhotoViewerViewModel(
            request: PhotoViewerRequest(clientID: client.id, photos: [photo], start: photo), vault: world.vault
        )
        await model.loadAsync()

        #expect(model.phase == .loaded && model.current?.id == photo.id)
        #expect(model.visibilityOptions(for: photo) == [.professionalOnly])
        await model.shareAsync(photo)
        #expect(model.sharing == nil)
    }

    @Test("A shared photo goes into a protected temporary file that is gone once the sheet closes")
    func shareDeletesTheFile() async throws {
        let world = try await ClientsWorld.make()
        let client = makeClient(name: "Ana Costa")
        _ = try await world.repository.save(client)
        try await world.repository.save(makeConsentRecord(clientID: client.id, kind: .photos))
        let photo = makePhoto(clientID: client.id, visibility: .shareWithClient)
        try await world.repository.save(photo, data: PhotoData(image: Data([1, 2, 3]), thumbnail: Data([1])))
        let model = PhotoViewerViewModel(
            request: PhotoViewerRequest(clientID: client.id, photos: [photo], start: photo), vault: world.vault
        )
        await model.loadAsync()

        await model.shareAsync(photo)
        let url = try #require(model.sharing?.url)
        #expect(url.lastPathComponent == "before.jpg")
        #expect(FileManager.default.fileExists(atPath: url.path))
        model.shareFinished()
        #expect(model.sharing == nil)
        #expect(!FileManager.default.fileExists(atPath: url.path))
    }

    @Test("Changing who can see a photo is saved and shown at once")
    func visibilityChange() async throws {
        let world = try await ClientsWorld.make()
        let client = makeClient(name: "Ana Costa")
        _ = try await world.repository.save(client)
        try await world.repository.save(makeConsentRecord(clientID: client.id, kind: .photos))
        let photo = makePhoto(clientID: client.id)
        try await world.repository.save(photo, data: PhotoData(image: Data([1, 2]), thumbnail: Data([1])))
        let model = PhotoViewerViewModel(
            request: PhotoViewerRequest(clientID: client.id, photos: [photo], start: photo), vault: world.vault
        )
        await model.loadAsync()

        await model.setVisibilityAsync(.shareWithClient, of: photo)
        #expect(model.current?.visibility == .shareWithClient)
        let stored = try #require(try await world.repository.photos(for: client.id).first)
        #expect(stored.visibility == .shareWithClient)
    }
}
