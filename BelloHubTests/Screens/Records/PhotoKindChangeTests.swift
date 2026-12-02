//
//  PhotoKindChangeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D143d: the kind of a saved photo changes later, from a long press or the viewer, on a locked visit too, and keeps
/// everything else about the photo.
@MainActor
@Suite("Photo kind change", .serialized)
struct PhotoKindChangeTests {
    private struct World {
        let clients: ClientsWorld
        let client: Client
        let photo: Photo
        let record: TreatmentRecord
    }

    /// A visit locked three days ago with one "before".
    private func makeWorld() async throws -> World {
        let world = try await ClientsWorld.make()
        let client = makeClient(name: "Ana Costa")
        _ = try await world.repository.save(client)
        let record = TreatmentRecord(clientID: client.id, serviceName: "Glow", createdAt: TestClock.days(-3))
        try await world.repository.save(record)
        let photo = makePhoto(clientID: client.id, recordID: record.id)
        try await world.repository.save(photo, data: PhotoData(image: Data([1, 2]), thumbnail: Data([1])))
        return World(clients: world, client: client, photo: photo, record: record)
    }

    @Test("The kind is saved, the bytes and a visibility changed meanwhile stay")
    func savesOnlyTheKind() async throws {
        let world = try await makeWorld()
        let repository = world.clients.repository
        var shared = world.photo
        shared.visibility = .shareWithClient
        try await repository.save(shared, data: PhotoData(image: Data([1, 2]), thumbnail: Data([1])))

        let saved = try await repository.setKind(.after, of: world.photo)

        #expect(saved.kind == .after && saved.visibility == .shareWithClient)
        #expect(try await repository.photos(for: world.client.id) == [saved])
        #expect(try await repository.photoData(id: saved.id).image == Data([1, 2]))
    }

    @Test("A photo that went cannot change, and the toast says so; the same kind does nothing")
    func failures() async throws {
        let world = try await makeWorld()
        let rig = ToastRig()
        #expect(await PhotoKindChange.perform(
            .before, of: world.photo, repository: world.clients.repository, toasts: rig.service
        ) == nil)
        #expect(rig.current == nil)

        try await world.clients.repository.deletePhoto(id: world.photo.id)
        #expect(await PhotoKindChange.perform(
            .after, of: world.photo, repository: world.clients.repository, toasts: rig.service
        ) == nil)
        #expect(rig.kind == .problem && rig.message == RecordToast.photoChangeFailed)

        let closed = ToastRig()
        #expect(await PhotoKindChange.perform(.after, of: world.photo, repository: nil, toasts: closed.service) == nil)
        #expect(closed.kind == .problem)
    }

    @Test("The client's photos change a kind and show it at once")
    func clientRecord() async throws {
        let world = try await makeWorld()
        let rig = ToastRig()
        let model = ClientProfileViewModel(
            clientID: world.client.id, vault: world.clients.vault, profile: world.clients.profile,
            now: { TestClock.now }
        )
        model.startListening()
        defer { model.stopListening() }
        #expect(await Wait.untilMain { !model.timeline.visits.isEmpty })

        await model.setPhotoKindAsync(.after, of: world.photo, toasts: rig.service)

        #expect(await Wait.untilMain { model.timeline.visits.first?.photos.first?.kind == .after })
        #expect(rig.current == nil, "the tile shows it; VoiceOver hears it")
        #expect(!rig.announcer.lines.isEmpty)
    }

    @Test("A locked visit's photo changes kind with no correction in its history, and a pair then offers the post")
    func lockedVisit() async throws {
        let world = try await makeWorld()
        let repository = world.clients.repository
        let second = makePhoto(
            clientID: world.client.id, recordID: world.record.id, takenAt: TestClock.days(-2), kind: .before
        )
        try await repository.save(second, data: PhotoData(image: Data([3]), thumbnail: Data([3])))
        let model = VisitDetailViewModel(
            recordID: world.record.id, vault: world.clients.vault, profile: world.clients.profile,
            now: { TestClock.now }
        )
        await model.loadAsync()
        #expect(model.state == .locked && model.postRequest == nil)
        let trail = model.trail.count

        await model.setPhotoKindAsync(.after, of: second)

        #expect(model.trail.count == trail && model.corrections.isEmpty)
        let request = try #require(model.postRequest)
        #expect(request.photos.map(\.id) == [world.photo.id, second.id] && request.procedure == "Glow")
    }

    @Test("The viewer changes the kind and stays on the photo")
    func viewer() async throws {
        let world = try await makeWorld()
        let model = PhotoViewerViewModel(
            request: PhotoViewerRequest(clientID: world.client.id, photos: [world.photo], start: world.photo),
            vault: world.clients.vault, permission: FakePostPermissionStore()
        )
        await model.loadAsync()

        await model.setKindAsync(.progress, of: world.photo)

        #expect(model.current?.id == world.photo.id && model.current?.kind == .progress)
        #expect(!model.isWorking && model.errorMessage == nil)
    }
}
