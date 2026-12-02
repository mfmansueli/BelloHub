//
//  CameraViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The Camera screen's state with a fake camera: what it opens with, the After matched to its Before, the steady shot,
/// the review, and what VoiceOver hears.
@MainActor
@Suite("CameraViewModel", .serialized)
struct CameraViewModelTests {
    private struct Rig {
        let model: CameraViewModel
        let camera: FakeCameraCapture
        let world: TreatmentFlowWorld
        let announcer: RecordingAnnouncer
    }

    private func makeRig(
        kind: PhotoKind? = nil, camera: FakeCameraCapture = FakeCameraCapture(),
        permission: PermissionStatus = .granted,
        world given: TreatmentFlowWorld? = nil, pause: @escaping @MainActor (Duration) async -> Void = { _ in }
    ) async throws -> Rig {
        let world: TreatmentFlowWorld = if let given { given } else { try await TreatmentFlowWorld.make() }
        let announcer = RecordingAnnouncer()
        let model = CameraViewModel(
            flow: world.model, kind: kind ?? world.model.nextPhotoKind, camera: camera,
            permissions: PermissionService(provider: FakePermissionProvider(answers: [.camera: permission])),
            announce: announcer.announce, pause: pause
        )
        await model.prepare()
        await model.prepareForKind()
        return Rig(model: model, camera: camera, world: world, announcer: announcer)
    }

    // MARK: - Opening

    @Test("The first photo of a visit opens on Before, with automatic light and nothing laid over it")
    func opensOnBefore() async throws {
        let rig = try await makeRig()
        #expect(rig.model.kind == .before)
        #expect(rig.model.isReady && rig.camera.isRunning)
        #expect(rig.camera.locked == nil && !rig.model.matchesBefore)
        #expect(rig.model.reference == nil && rig.model.lastPhoto == nil)
    }

    @Test("A camera she does not allow never starts")
    func denied() async throws {
        let rig = try await makeRig(permission: .denied)
        #expect(rig.model.permission == .denied)
        #expect(!rig.model.isReady && !rig.camera.isRunning)
        await rig.model.take()
        #expect(rig.camera.captures == 0)
    }

    // MARK: - The After matches its Before

    @Test("The After opens with the Before's exposure, white balance, zoom and flash, and the Before over the picture")
    func afterMatchesBefore() async throws {
        let first = try await makeRig()
        first.camera.automatic.iso = 320
        first.camera.automatic.redGain = 2.4
        first.camera.automatic.zoomFactor = 2
        first.model.toggleFlash()
        await first.model.take()
        #expect(await first.model.save())
        let taken = try #require(first.world.model.photos.first?.photo.captureSettings)
        #expect(taken.iso == 320 && taken.redGain == 2.4 && taken.zoomFactor == 2 && taken.usedFlash)

        let after = try await makeRig(world: first.world)
        #expect(after.model.kind == .after)
        #expect(after.camera.locked == taken)
        #expect(after.model.matchesBefore && after.model.isFlashOn && after.camera.flashOn)
        #expect(after.model.reference == Data([1]), "the Before lies over the picture")
        #expect(after.model.showsReference)
        #expect(after.model.lastPhoto?.photo.kind == .before)

        await after.model.take()
        #expect(after.model.shot?.settings == taken, "the After is taken with the Before's light")
    }

    @Test("The settings come back with the draft from the vault, and nowhere else is written")
    func settingsSurviveInTheVault() async throws {
        let rig = try await makeRig()
        await rig.model.take()
        #expect(await rig.model.save())
        let stored = try await rig.world.repository.photos(for: rig.world.client.id)
        #expect(stored.first?.captureSettings == rig.camera.automatic)
    }

    @Test("Another kind gives automatic light back, and After takes the Before's again")
    func kindUnlocks() async throws {
        let rig = try await makeRig()
        rig.model.toggleFlash()
        await rig.model.take()
        #expect(await rig.model.save())

        let after = try await makeRig(world: rig.world)
        #expect(after.model.matchesBefore)
        await after.model.choose(.progress)
        #expect(after.camera.locked == nil && !after.model.matchesBefore)
        #expect(!after.model.isFlashOn && !after.camera.flashOn, "the Before's flash went with its light")
        await after.model.choose(.after)
        #expect(after.camera.locked != nil && after.model.matchesBefore)
    }

    @Test("A Before from the library has no light to copy")
    func libraryBefore() async throws {
        let rig = try await makeRig()
        rig.model.review(imported: Data([7]))
        #expect(await rig.model.save())
        let after = try await makeRig(world: rig.world)
        #expect(after.model.kind == .after)
        #expect(after.camera.locked == nil && !after.model.matchesBefore)
        #expect(after.model.reference == Data([7]))
    }

    // MARK: - Taking

    @Test("The shot waits for a steady hand and goes as soon as it is still")
    func waitsForSteady() async throws {
        var waits = 0
        weak var model: CameraViewModel?
        let rig = try await makeRig(pause: { _ in
            waits += 1
            if waits == 3 { model?.apply(CameraReading(rotationRate: 0.01)) }
        })
        model = rig.model
        rig.model.apply(CameraReading(rotationRate: 1))
        await rig.model.take()
        #expect(waits == 3)
        #expect(rig.model.shot != nil)
    }

    @Test("A hand that never stops still gets its photo, after a short limit")
    func steadyLimit() async throws {
        var waited = Duration.zero
        let rig = try await makeRig(pause: { waited += $0 })
        rig.model.apply(CameraReading(rotationRate: 3))
        await rig.model.take()
        #expect(waited == SteadyRules.limit)
        #expect(rig.model.shot != nil && rig.model.shotCount == 1)
    }

    @Test("A failed shot says so and stays on the camera")
    func failedShot() async throws {
        let camera = FakeCameraCapture()
        camera.fails = true
        let rig = try await makeRig(camera: camera)
        await rig.model.take()
        #expect(rig.model.shot == nil && rig.model.shotCount == 0 && !rig.model.isTaking)
        #expect(rig.world.model.failure == .photo)
    }

    @Test("A second tap while a photo is under review takes nothing")
    func noSecondShot() async throws {
        let rig = try await makeRig()
        await rig.model.take()
        await rig.model.take()
        #expect(rig.camera.captures == 1)
    }

    // MARK: - Review

    @Test("On the review she changes the kind and who sees it, and that is what is saved")
    func reviewChanges() async throws {
        let rig = try await makeRig(world: try await TreatmentFlowWorld.make(withPhotoConsent: true))
        await rig.model.take()
        await rig.model.choose(.progress)
        rig.model.visibility = .shareWithClient
        #expect(await rig.model.save())
        let photo = try #require(rig.world.model.photos.first?.photo)
        #expect(photo.kind == .progress && photo.visibility == .shareWithClient)
    }

    @Test("Retake drops the photo and prepares the camera for the kind chosen on the review")
    func retake() async throws {
        let rig = try await makeRig()
        await rig.model.take()
        #expect(await rig.model.save())
        let next = try await makeRig(kind: .before, world: rig.world)
        #expect(next.camera.locked == nil)
        await next.model.take()
        await next.model.choose(.after)
        #expect(next.camera.locked == nil, "nothing changes while she reviews")
        await next.model.retake()
        #expect(next.model.shot == nil)
        #expect(next.camera.locked != nil)
        #expect(next.world.model.photos.count == 1)
    }

    @Test("A library photo that cannot be read says so")
    func unreadableImport() async throws {
        let rig = try await makeRig()
        rig.model.review(imported: nil)
        #expect(rig.model.shot == nil && rig.world.model.failure == .photo)
    }

    // MARK: - Zoom and flash

    @Test("2x is offered only where the iPhone has it, and not while the Before's zoom is held")
    func zoom() async throws {
        let plain = try await makeRig()
        #expect(!plain.model.offersZoom)

        let camera = FakeCameraCapture()
        camera.availableZooms = CameraZoom.allCases
        let rig = try await makeRig(camera: camera)
        #expect(rig.model.offersZoom)
        await rig.model.toggleZoom()
        #expect(rig.model.zoom == .close && camera.zoom == .close)
        await rig.model.take()
        #expect(await rig.model.save())
        let after = try await makeRig(camera: camera, world: rig.world)
        #expect(after.model.matchesBefore && !after.model.offersZoom)
    }

    // MARK: - Measures

    @Test("VoiceOver hears each change of the level and the light once")
    func announcements() async throws {
        let rig = try await makeRig()
        for roll in [0.0, 0.2, 1.5, 7, 8, 0] { rig.model.apply(CameraReading(roll: roll, brightness: 8)) }
        #expect(rig.announcer.lines.count == 3, "level, tilted, level: \(rig.announcer.lines)")
        for light in [2.0, 2, 4, 5, 8] { rig.model.apply(CameraReading(roll: 0, brightness: light)) }
        #expect(rig.announcer.lines.count == 5, "low light, enough light: \(rig.announcer.lines)")
        #expect(!rig.model.isLowLight)
    }

    @Test("The measures of the camera reach the screen while it listens")
    func follows() async throws {
        let rig = try await makeRig()
        let listening = Task { await rig.model.follow() }
        await Wait.untilMain { rig.camera.hasListener }
        rig.camera.measure(CameraReading(roll: 7, rotationRate: 0, brightness: 1))
        await Wait.untilMain { rig.model.isLowLight }
        #expect(rig.model.level == .tilted(-7))
        rig.camera.endReadings()
        await listening.value
    }
}
