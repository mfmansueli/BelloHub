//
//  CameraViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// The state of the Camera screen (5.8): which kind the photo is, the earlier photo laid over the picture, the shot
/// under review, and what the iPhone measures while she frames (level, light, movement). The visit's data stays in
/// `TreatmentFlowViewModel`; the rules are pure types in `Support/`. The photo's bytes live in memory only.
@MainActor
@Observable
final class CameraViewModel {
    /// Light enough to see the live picture through it, strong enough to find the outline.
    static let referenceOpacityRange = 0.15...0.6

    let flow: TreatmentFlowViewModel
    private(set) var kind: PhotoKind
    var visibility = PhotoVisibility.professionalOnly

    // The earlier photo.
    var showsReference = true
    var referenceOpacity = 0.35
    /// Decrypted in memory; nil when the client has no earlier photo.
    private(set) var reference: Data?
    private(set) var referenceDay: Date?

    // The camera.
    private(set) var isReady = false
    private(set) var isTaking = false
    /// Photos taken on this screen; the flash of the screen and its haptic watch it.
    private(set) var shotCount = 0
    private(set) var isFlashOn = false
    private(set) var zooms: [CameraZoom] = [.wide]
    private(set) var zoom = CameraZoom.wide
    /// The light and zoom are the ones of this visit's Before.
    private(set) var matchesBefore = false
    /// The photo under review; nil while the camera is live.
    private(set) var shot: CapturedShot?

    // What the iPhone measures.
    private(set) var level = LevelRules.State.hidden
    private(set) var isLowLight = false
    @ObservationIgnored private var rotationRate: Double?
    /// The kind whose reference and light the camera has now.
    @ObservationIgnored private var preparedKind: PhotoKind?

    @ObservationIgnored let camera: any CameraCapturing
    @ObservationIgnored private let permissions: PermissionService
    @ObservationIgnored private let announce: @MainActor (String) -> Void
    @ObservationIgnored private let pause: @MainActor (Duration) async -> Void

    init(
        flow: TreatmentFlowViewModel, kind: PhotoKind, camera: any CameraCapturing, permissions: PermissionService,
        announce: @escaping @MainActor (String) -> Void = ToastService.postAnnouncement,
        pause: @escaping @MainActor (Duration) async -> Void = { try? await Task.sleep(for: $0) }
    ) {
        self.flow = flow
        self.kind = kind
        self.camera = camera
        self.permissions = permissions
        self.announce = announce
        self.pause = pause
    }

    // MARK: - Derived

    var permission: PermissionStatus { permissions.status(of: .camera) }

    var isReviewing: Bool { shot != nil }

    /// The last photo she added to this visit, beside the shutter: an imported one may be older than the rest.
    var lastPhoto: FlowPhoto? { flow.photos.last }

    var offersZoom: Bool { zooms.contains(.close) && !matchesBefore }

    // MARK: - Opening

    /// Asks for the camera (once) and starts it. Safe to call again, for example back from Settings.
    func prepare() async {
        guard camera.hasCamera else { return }
        await permissions.refresh()
        if permissions.status(of: .camera) == .notDetermined { await permissions.request(.camera) }
        guard permissions.status(of: .camera) == .granted else { return }
        await camera.start()
        zooms = await camera.zooms()
        await matchLight()
        isReady = true
    }

    func close() {
        camera.stop()
    }

    // MARK: - Kind

    func choose(_ kind: PhotoKind) async {
        guard kind != self.kind else { return }
        self.kind = kind
        // While she reviews, the camera waits: a retake prepares it for the new kind.
        if !isReviewing { await prepareForKind() }
    }

    /// The earlier photo and the light for the chosen kind.
    func prepareForKind() async {
        guard preparedKind != kind else { return }
        preparedKind = kind
        let wanted = kind
        let found = await flow.framingReferenceShot(for: wanted)
        // She chose another kind while the vault was read: its own answer wins.
        guard wanted == kind else { return }
        reference = found?.image
        referenceDay = found?.takenAt
        if isReady { await matchLight() }
    }

    /// Holds the Before's light and zoom for an After; automatic for everything else.
    private func matchLight() async {
        if let settings = flow.matchingSettings(for: kind) {
            await camera.lock(to: settings)
            matchesBefore = true
            setFlash(settings.usedFlash)
        } else {
            await camera.unlock()
            await camera.setZoom(zoom)
            // The Before's flash goes with its light; one she turned on herself stays.
            if matchesBefore { setFlash(false) }
            matchesBefore = false
        }
    }

    // MARK: - Controls

    func toggleReference() { showsReference.toggle() }

    func toggleFlash() { setFlash(!isFlashOn) }

    private func setFlash(_ isOn: Bool) {
        isFlashOn = isOn
        camera.setFlash(isOn)
    }

    func toggleZoom() async {
        zoom = zoom == .wide ? .close : .wide
        await camera.setZoom(zoom)
    }

    // MARK: - Measures

    /// Follows the iPhone while the camera is live; ends when the caller's task does.
    func follow() async {
        for await reading in camera.readings() {
            guard !Task.isCancelled else { return }
            apply(reading)
        }
    }

    /// VoiceOver hears each change once: the limits of the rules keep it from repeating at the edge.
    func apply(_ reading: CameraReading) {
        rotationRate = reading.rotationRate
        let nextLevel = LevelRules.state(roll: reading.roll, previous: level)
        if nextLevel != level {
            let wasLevel = level == .level
            level = nextLevel
            if nextLevel == .level {
                say("treatmentFlow.camera.level.straight")
            } else if wasLevel {
                say("treatmentFlow.camera.level.tilted")
            }
        }
        let low = LowLightRules.isLow(brightness: reading.brightness, wasLow: isLowLight)
        if low != isLowLight {
            isLowLight = low
            say(low ? "treatmentFlow.camera.lowLight" : "treatmentFlow.camera.lowLight.over")
        }
    }

    private func say(_ text: LocalizedStringResource) {
        announce(text.resolved(in: flow.locale))
    }

    // MARK: - Taking

    func takeTapped() { Task { await take() } }

    /// Waits for a steady hand, for a moment at most, then takes the photo.
    func take() async {
        guard isReady, !isTaking, !isReviewing else { return }
        isTaking = true
        defer { isTaking = false }
        var waited = Duration.zero
        while !SteadyRules.isSteady(rotationRate: rotationRate), waited < SteadyRules.limit {
            await pause(SteadyRules.step)
            waited += SteadyRules.step
        }
        do {
            shot = try await camera.capture()
            shotCount += 1
            flow.failure = nil
        } catch {
            flow.failure = .photo
        }
    }

    /// A photo chosen from the library goes through the same review.
    func review(imported data: Data?) {
        guard let data else {
            flow.failure = .photo
            return
        }
        flow.failure = nil
        shot = CapturedShot(data: data, isImported: true)
    }

    func retake() async {
        shot = nil
        flow.failure = nil
        await prepareForKind()
    }

    /// Saves the photo under review. True when it is in the visit.
    func save() async -> Bool {
        guard let shot else { return false }
        let saved = await flow.addPhoto(
            shot.data, kind: kind, visibility: visibility, captureSettings: shot.settings, isImported: shot.isImported
        )
        // W41: back on the form, the tile is the result; VoiceOver hears it.
        if saved { flow.toasts.announce(TreatmentToast.photoSaved, haptic: true) }
        return saved
    }
}
