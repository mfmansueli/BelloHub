//
//  TreatmentFlowToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// TS-02: what the visit form says that its screen does not show (docs/plans/toasts.md W44, W45).
@MainActor
@Suite("TreatmentFlow toasts")
struct TreatmentFlowToastTests {
    @Test("A deleted photo leaves at once with Undo, and Undo saves the same photo again (W45)")
    func deletedPhotoComesBackWithUndo() async throws {
        let toasts = ToastProbe()
        let world = try await TreatmentFlowWorld.make(toasts: toasts)
        world.model.set("Calm skin.", for: TreatmentFormField.notesKey)
        #expect(await world.model.addPhoto(Data([1, 2, 3]), kind: .before))
        let photo = try #require(world.model.photos.first)

        await world.model.deletePhoto(photo.id)

        #expect(world.model.photos.isEmpty)
        #expect(try await world.repository.photos(for: world.client.id).isEmpty)
        #expect(toasts.current?.message == TreatmentToast.photoDeleted)
        #expect(toasts.current?.action?.title == .undo)

        toasts.tapAction()
        #expect(await Wait.untilMain { toasts.current?.message == TreatmentToast.photoBack })
        #expect(world.model.photos.map(\.id) == [photo.id])
        #expect(try await world.repository.photos(for: world.client.id).map(\.id) == [photo.id])
    }

    @Test("Undo brings the only photo back even when its draft went with it (W45)")
    func undoRestoresTheDraftToo() async throws {
        let toasts = ToastProbe()
        let world = try await TreatmentFlowWorld.make(toasts: toasts)
        #expect(await world.model.addPhoto(Data([4]), kind: .before))
        let photo = try #require(world.model.photos.first)

        await world.model.deletePhoto(photo.id)
        #expect(world.model.savedRecord == nil, "a draft held only by the photo leaves with it")

        toasts.tapAction()
        #expect(await Wait.untilMain { toasts.current?.message == TreatmentToast.photoBack })
        let stored = try await world.repository.photos(for: world.client.id)
        #expect(stored.map(\.recordID) == [world.model.recordID])
        #expect(try await world.repository.records(for: world.client.id).count == 1)
    }

    @Test("Changing who can see a photo says so, since the tile does not show it (W44)")
    func visibilityChangeToasts() async throws {
        let toasts = ToastProbe()
        let world = try await TreatmentFlowWorld.make(toasts: toasts)
        #expect(await world.model.addPhoto(Data([5]), kind: .before))
        let photo = try #require(world.model.photos.first)

        await world.model.setVisibility(.shareWithClient, for: photo.id)

        #expect(toasts.current?.kind == .done)
        #expect(toasts.current?.message == RecordToast.photoUpdated)
    }

    /// The three changes to a photo already on the form.
    enum PhotoChange: CaseIterable {
        case visibility, kind, deletion
    }

    @Test("A change to a photo that could not be saved says so, changes nothing and is not a photo to take again",
          arguments: PhotoChange.allCases)
    func failedPhotoChange(change: PhotoChange) async throws {
        let toasts = ToastProbe()
        let world = try await TreatmentFlowWorld.make(toasts: toasts)
        #expect(await world.model.addPhoto(Data([6]), kind: .before))
        let photo = try #require(world.model.photos.first)
        let vault = try #require(world.repository as? InMemoryClientRecordRepository)
        await vault.setFailsPhotoWrites(true)

        switch change {
        case .visibility: await world.model.setVisibility(.portfolio, for: photo.id)
        case .kind: await world.model.setKind(.after, for: photo.id)
        case .deletion: await world.model.deletePhoto(photo.id)
        }

        #expect(toasts.current?.kind == .problem)
        #expect(toasts.current?.message == RecordToast.photoChangeFailed)
        #expect(world.model.failure == nil)
        #expect(world.model.photos.map(\.photo) == [photo.photo])
        #expect(try await world.repository.photos(for: world.client.id) == [photo.photo])
    }
}
