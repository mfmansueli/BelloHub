//
//  CameraStepContentView.swift
//  BelloHub
//

import SwiftUI

/// The camera's screen: live (`CameraLiveView`), then the review of the shot (`CameraReviewView`), and what it says
/// when there is no camera or it is not allowed. Dark in both appearances and portrait (D143a). The permission goes
/// through `PermissionService`; a denied one gets an explanation and the way to Settings.
struct CameraStepContentView: View {
    @State private var viewModel: CameraViewModel
    @State private var settings = SystemSettingsOpener()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(viewModel: CameraViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                content(in: proxy.size)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .captureFlash(trigger: viewModel.shotCount)
            .background(CameraPalette.surround.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .navigationTitle(Text(viewModel.kind.title))
            .toolbar { toolbar }
        }
        // The cover does not inherit the flow's glove size (`TreatmentFlowView`).
        .controlSize(.large)
        .preferredColorScheme(.dark)
        .task { await viewModel.prepare() }
        .task { await viewModel.prepareForKind() }
        // RT-13: back from Settings the permission is read again, so a camera she allowed opens without a relaunch
        // (when iOS did not restart Bello Hub for the change, which it may do).
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active, !viewModel.isReady else { return }
            Task { await viewModel.prepare() }
        }
        .onAppear { OrientationLock.shared.lockPortrait() }
        .onDisappear {
            viewModel.close()
            OrientationLock.shared.unlock()
        }
    }

    @ViewBuilder
    private func content(in room: CGSize) -> some View {
        let showsPrivacy = CameraLayoutRules.showsPrivacy(
            in: room, isAccessibilitySize: dynamicTypeSize.isAccessibilitySize
        )
        if let shot = viewModel.shot {
            CameraReviewView(
                viewModel: viewModel, shot: shot, room: room, showsPrivacy: !showsPrivacy, onSaved: { dismiss() }
            )
        } else if !viewModel.camera.hasCamera {
            unavailable
        } else {
            switch viewModel.permission {
            case .denied: denied
            case .notDetermined: ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            case .granted:
                CameraLiveView(
                    viewModel: viewModel, pictureSize: CameraLayoutRules.preview(in: room), showsPrivacy: showsPrivacy
                )
            }
        }
    }

    /// The controls of the live camera only; on the review the title says the kind.
    private var isLive: Bool {
        viewModel.permission == .granted && viewModel.camera.hasCamera && !viewModel.isReviewing
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .close) { dismiss() }
                .accessibilityIdentifier("treatmentFlow.camera.closeButton")
                .keyboardShortcut(.cancelAction)
        }
        if isLive {
            ToolbarItem(placement: .principal) { CameraKindMenu(viewModel: viewModel, textSize: dynamicTypeSize) }
            if viewModel.camera.supportsFlash {
                // A bar button drops the "selected" trait and the colors of its label (seen on iOS 27), so this one
                // brings its own surface instead of the bar's.
                ToolbarItem(placement: .topBarTrailing) { flash }
                    .sharedBackgroundVisibility(.hidden)
            }
        }
    }

    private var flash: some View {
        GlassIconButton(
            icon: viewModel.isFlashOn ? .boltOn : .boltOff, label: Text("treatmentFlow.camera.flash"),
            isOn: viewModel.isFlashOn
        ) {
            viewModel.toggleFlash()
        }
        .accessibilityIdentifier("treatmentFlow.camera.flashToggle")
    }

    // MARK: - Unavailable and denied

    private var unavailable: some View {
        EmptyState(
            icon: .camera, title: "treatmentFlow.camera.unavailable.title",
            message: "treatmentFlow.camera.unavailable.message"
        )
        .accessibilityIdentifier("treatmentFlow.camera.unavailable")
        .centeredOnScreen(showsMist: false)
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
        .centeredOnScreen(showsMist: false)
    }

    /// The visit is saved first: iOS may restart Bello Hub when she changes the camera permission, and the draft is
    /// what she comes back to. When the save fails (a finalized record with a needed field cleared) Settings does not
    /// open: the camera step closes so the marked fields show, and the "saved before Settings opens" promise holds.
    private func openSettings() {
        Task {
            guard await viewModel.flow.saveBeforeLeaving() else {
                dismiss()
                return
            }
            settings.openSettings()
        }
    }
}
