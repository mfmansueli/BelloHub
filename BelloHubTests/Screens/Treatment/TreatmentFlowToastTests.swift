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
        let world = try await TreatmentFlowWorld.make(withPhotoConsent: true, toasts: toasts)
        #expect(await world.model.addPhoto(Data([5]), kind: .before))
        let photo = try #require(world.model.photos.first)
        let other = try #require(world.model.allowedVisibilities.first { $0 != photo.photo.visibility })

        await world.model.setVisibility(other, for: photo.id)

        #expect(toasts.current?.kind == .done)
        #expect(toasts.current?.message == RecordToast.photoUpdated)
    }
}
