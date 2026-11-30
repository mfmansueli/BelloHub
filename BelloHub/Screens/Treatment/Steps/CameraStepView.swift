//
//  CameraStepView.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// 5.8 Camera: the app's own camera, so a photo is saved only in Bello and never in the camera roll. It covers the
/// whole screen, in portrait (VISIT-2 item 31), with the photo's exact 3:4 frame between Before / After / Progress on
/// top and the controls under it (`CameraFrameLayout`); the previous photo's day is tagged inside the frame.
/// The permission goes through `PermissionService`; a denied permission gets an explanation and the way to
/// Settings (and the library stays available on the previous screen). After a shot she reviews it, chooses who can
/// see it, and retakes or saves. When this client has an earlier photo, it can be laid over the preview as a framing
/// reference (routine item 11, `FramingReferenceRules`): "Show previous photo" with an opacity slider and a short
/// guide. The reference lives in
/// memory only and is never part of the photo taken.
struct CameraStepView: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    @State private var kind: PhotoKind

    @Environment(PermissionService.self) private var permissions
    @Environment(\.cameraCapture) private var camera
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.locale) private var locale
    @State private var settings = SystemSettingsOpener()
    @State private var shot: Data?
    @State private var visibility = PhotoVisibility.professionalOnly
    @State private var flashOn = false
    /// The framing reference, decrypted in memory; nil when the client has no earlier photo.
    @State private var reference: Data?
    /// When the reference was taken; nil when there is none.
    @State private var referenceDay: Date?
    @State private var loadedReference = false
    @State private var showsReference = true
    @State private var referenceOpacity = Self.defaultReferenceOpacity
    @State private var isTaking = false
    @State private var isReady = false
    /// Photos taken on this screen; the flash and its haptic watch it.
    @State private var shotCount = 0
    @Environment(\.motionPolicy) private var motion

    /// Light enough to see the live picture through it, strong enough to find the outline.
    private static let defaultReferenceOpacity = 0.35
    private static let referenceOpacityRange = 0.15...0.6

    init(viewModel: TreatmentFlowViewModel, kind: PhotoKind) {
        self.viewModel = viewModel
        _kind = State(initialValue: kind)
    }

    var body: some View {
        NavigationStack {
            content
                .captureFlash(trigger: shotCount)
                .background(Palette.bg)
                .navigationBarTitleDisplayMode(.inline)
                .navigationTitle(Text(kind.title))
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .close) { dismiss() }
                            .accessibilityIdentifier("treatmentFlow.camera.closeButton")
                    }
                }
        }
        .task { await prepare() }
        .task(id: kind) {
            let shot = await viewModel.framingReferenceShot(for: kind)
            reference = shot?.image
            referenceDay = shot?.takenAt
            loadedReference = true
        }
        // RT-13: back from Settings the permission is read again, so a camera she allowed opens without a relaunch
        // (when iOS did not restart Bello Hub for the change, which it may do).
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active, !isReady else { return }
            Task { await prepare() }
        }
        .onAppear { OrientationLock.shared.lockPortrait() }
        .onDisappear {
            camera.stop()
            OrientationLock.shared.unlock()
        }
    }

    @ViewBuilder
    private var content: some View {
        if let shot {
            review(shot)
        } else if !camera.hasCamera {
            unavailable
        } else {
            switch permissions.status(of: .camera) {
            case .denied: denied
            case .notDetermined: ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            case .granted: live
            }
        }
    }

    // MARK: - Live

    private var live: some View {
        CameraFrameLayout {
            SegmentedChoiceRow(
                title: "treatmentFlow.photos.kind", selection: $kind, options: PhotoKind.allCases,
                label: { $0.title.resolved(in: locale) }, identifier: "treatmentFlow.camera.kindPicker",
                titleStyle: .menuOnly
            )
            .padding(.horizontal, Spacing.gutter)
        } frame: {
            ZStack(alignment: .topLeading) {
                CameraPreview(camera: camera)
                // The reference fades in and out with the switch (0.28 s; a short crossfade with Reduce Motion).
                if showsReference, let reference {
                    DataImage(data: reference).opacity(referenceOpacity)
                        .allowsHitTesting(false).accessibilityHidden(true)
                        .transition(.opacity)
                    FramingGuides().allowsHitTesting(false).transition(.opacity)
                }
                if loadedReference {
                    CameraReferenceTag(day: referenceDay.map(viewModel.formatters.dayMonth)).padding(Spacing.sm)
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel(Text("treatmentFlow.camera.preview"))
            .accessibilityIdentifier("treatmentFlow.camera.preview")
        } controls: {
            controls
        } actions: {
            shutter
        }
        .animation(MotionChange.animation(.fade, policy: motion), value: showsReference)
    }

    /// Under the frame, the switch, the slider and the flash first (reachable without scrolling at the largest sizes),
    /// then the reference's guide and what stays private.
    @ViewBuilder
    private var controls: some View {
        if reference != nil { referenceControls }
        if camera.supportsFlash {
            // The glove size on the label itself: a frame outside the toggle drew space that did not answer
            // (F2-13, a 16 x 22 pt target).
            Toggle(isOn: $flashOn) {
                Image(icon: .bolt)
                    .font(Typography.bodyStrong)
                    .frame(minWidth: Spacing.gloveTarget, minHeight: Spacing.gloveTarget)
                    .contentShape(Rectangle())
            }
            .toggleStyle(.button)
            .accessibilityLabel(Text("treatmentFlow.camera.flash"))
            .accessibilityShowsLargeContentViewer {
                Label { Text("treatmentFlow.camera.flash") } icon: { Image(icon: .bolt) }
            }
            .accessibilityIdentifier("treatmentFlow.camera.flashToggle")
            .onChange(of: flashOn) { _, new in camera.setFlash(new) }
        }
        if reference != nil, showsReference {
            Text("treatmentFlow.camera.reference.guide").font(Typography.footnote).foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                .transition(.opacity)
        }
        Text("treatmentFlow.camera.private").font(Typography.meta).foregroundStyle(Palette.ink2)
            .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
    }

    /// Pinned under the controls, always on screen.
    private var shutter: some View {
        Button { Task { await take() } } label: { Text("treatmentFlow.camera.capture") }
            .buttonStyle(.belloPrimary)
            .buttonLoading(isTaking)
            .disabled(!isReady)
            .accessibilityIdentifier("treatmentFlow.camera.captureButton")
    }

    /// "Show previous photo" and how strongly it shows, above the capture button and never over the frame (on a
    /// 6.1-inch iPhone a card under the old scrolling preview sat behind the bar, out of sight and out of reach).
    /// Native switch and slider.
    @ViewBuilder
    private var referenceControls: some View {
        Toggle(isOn: $showsReference) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("treatmentFlow.camera.reference.toggle").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                Text("treatmentFlow.camera.reference.why").font(Typography.meta).foregroundStyle(Palette.ink2)
            }
        }
        // Sage like every switch of the app (`ToggleRow`): on the brand orange the white knob was under 3:1 in dark.
        .tint(Palette.sage)
        .frame(minHeight: Spacing.gloveTarget)
        .accessibilityIdentifier("treatmentFlow.camera.referenceToggle")
        if showsReference {
            HStack(spacing: Spacing.row) {
                Text("treatmentFlow.camera.reference.opacity").font(Typography.meta).foregroundStyle(Palette.ink2)
                    .accessibilityHidden(true)
                Slider(value: $referenceOpacity, in: Self.referenceOpacityRange) {
                    Text("treatmentFlow.camera.reference.opacity")
                }
                .tint(Palette.sage)
                .accessibilityValue(Text(referenceOpacity.formatted(.percent.precision(.fractionLength(0)))))
                .accessibilityIdentifier("treatmentFlow.camera.referenceOpacity")
            }
            .frame(minHeight: Spacing.gloveTarget)
            .transition(.opacity)
        }
    }

    // MARK: - Review

    /// The photo in the same frame, then who can see it and Save / Retake together under it (VISIT-2 item 43): at the
    /// largest text sizes the choices scroll with the buttons instead of sitting behind them.
    private func review(_ data: Data) -> some View {
        CameraFrameLayout {
            EmptyView()
        } frame: {
            DataImage(data: data)
                .accessibilityLabel(Text("treatmentFlow.camera.review"))
        } controls: {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                // "Who can see it" as segments (the approved prototype); they give way to the menu row when a word
                // would not fit whole (SEG-1).
                SegmentedChoiceRow(
                    title: "treatmentFlow.camera.who", selection: $visibility,
                    options: viewModel.allowedVisibilities, label: { $0.title.resolved(in: locale) },
                    identifier: "treatmentFlow.camera.visibilityPicker"
                )
                if !viewModel.hasPhotoConsent {
                    Text("treatmentFlow.camera.needsConsent").font(Typography.meta).foregroundStyle(Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let failure = viewModel.failure { TreatmentFailureNotice(failure: failure) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } actions: {
            Button { Task { await save(data) } } label: { Text("treatmentFlow.camera.save") }
                .buttonStyle(.belloPrimary)
                .buttonLoading(viewModel.isProcessingPhoto)
                .accessibilityIdentifier("treatmentFlow.camera.saveButton")
            Button { shot = nil; viewModel.failure = nil } label: { Text("treatmentFlow.camera.retake") }
                .buttonStyle(.belloTertiary)
                .accessibilityIdentifier("treatmentFlow.camera.retakeButton")
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("treatmentFlow.camera.reviewScreen")
    }

    // MARK: - Unavailable and denied

    private var unavailable: some View {
        EmptyState(
            icon: .camera, title: "treatmentFlow.camera.unavailable.title",
            message: "treatmentFlow.camera.unavailable.message"
        )
        .accessibilityIdentifier("treatmentFlow.camera.unavailable")
        .centeredOnScreen()
    }

    private var denied: some View {
        EmptyState(
            icon: .camera, title: "treatmentFlow.camera.denied.title",
            message: "treatmentFlow.camera.denied.message",
            actions: [
                .primary(Text("treatmentFlow.camera.denied.settings"), id: "treatmentFlow.camera.settingsButton") {
                    openSettings()
                },
                .tertiary(Text("treatmentFlow.camera.denied.back"), id: "treatmentFlow.camera.backButton") { dismiss() }
            ]
        )
        .accessibilityIdentifier("treatmentFlow.camera.denied")
        .centeredOnScreen()
    }

    // MARK: - Actions

    private func prepare() async {
        guard camera.hasCamera else { return }
        await permissions.refresh()
        if permissions.status(of: .camera) == .notDetermined { await permissions.request(.camera) }
        guard permissions.status(of: .camera) == .granted else { return }
        await camera.start()
        isReady = true
    }

    /// The visit is saved first: iOS may restart Bello Hub when she changes the camera permission, and the draft is
    /// what she comes back to. When the save fails (a finalized record with a needed field cleared) Settings does not
    /// open: the camera step closes so the marked fields show, and the "saved before Settings opens" promise holds.
    private func openSettings() {
        Task {
            guard await viewModel.saveBeforeLeaving() else {
                dismiss()
                return
            }
            settings.openSettings()
        }
    }

    private func take() async {
        isTaking = true
        defer { isTaking = false }
        do {
            shot = try await camera.capture()
            shotCount += 1
            viewModel.failure = nil
        } catch {
            viewModel.failure = .photo
        }
    }

    private func save(_ data: Data) async {
        if await viewModel.addPhoto(data, kind: kind, visibility: visibility) {
            // W41: back on the form, the tile is the result; VoiceOver hears it.
            viewModel.toasts.announce(TreatmentToast.photoSaved, haptic: true)
            dismiss()
        }
    }
}
