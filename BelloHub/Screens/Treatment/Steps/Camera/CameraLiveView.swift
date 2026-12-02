//
//  CameraLiveView.swift
//  BelloHub
//

import SwiftUI

/// The live camera: the 3:4 picture at full width with what helps her frame over it, and under it the shutter. The
/// picture never shrinks (D143b, `CameraLayoutRules`); the controls over it sit in its corners, clear of its middle.
struct CameraLiveView: View {
    @Bindable var viewModel: CameraViewModel
    let pictureSize: CGSize
    let showsPrivacy: Bool

    @State private var viewing: PhotoViewerRequest?
    @Environment(\.motionPolicy) private var motion

    private var showsReference: Bool { viewModel.showsReference && viewModel.reference != nil }

    var body: some View {
        VStack(spacing: 0) {
            picture
            VStack(spacing: 0) {
                if showsPrivacy {
                    CameraPrivacyLine()
                        .padding(.top, Spacing.md)
                        // After the shutter, the thumbnail and Gallery for VoiceOver.
                        .accessibilitySortPriority(-1)
                }
                Spacer(minLength: 0)
                CameraShutterRow(viewModel: viewModel) { viewing = $0 }
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .animation(MotionChange.animation(.fade, policy: motion), value: showsReference)
        .animation(MotionChange.animation(.fade, policy: motion), value: viewModel.isLowLight)
        .task { await viewModel.follow() }
        .cameraShutterButtons(isEnabled: viewModel.isReady && viewing == nil) { viewModel.takeTapped() }
        .belloFullScreenCover(item: $viewing) { PhotoViewerView(request: $0) }
    }

    private var picture: some View {
        ZStack {
            // The frame alone decides the size; the picture fills it and is cut to it, so a preview or a photo of
            // another shape never changes the layout.
            Color.clear
                .overlay { CameraPreview(camera: viewModel.camera) }
                .overlay {
                    // The earlier photo fades in and out with its button (a short crossfade with Reduce Motion).
                    if showsReference, let reference = viewModel.reference {
                        DataImage(data: reference).opacity(viewModel.referenceOpacity).transition(.opacity)
                    }
                }
                .overlay { FramingGuides() }
                .overlay { CameraLevelLine(viewModel: viewModel) }
                .clipped()
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("treatmentFlow.camera.preview"))
                .accessibilityAddTraits(.isImage)
                .accessibilityIdentifier("treatmentFlow.camera.preview")
                // Behind what is drawn over it: a higher priority also puts it in front of the buttons for VoiceOver's
                // touch, which then cannot reach them.
                .accessibilitySortPriority(-2)
            VStack(alignment: .leading, spacing: 0) {
                CameraNotices(viewModel: viewModel)
                Spacer(minLength: Spacing.sm)
                CameraOverlayRow(viewModel: viewModel)
            }
            .padding(Spacing.sm)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: pictureSize.width, height: pictureSize.height)
    }
}
