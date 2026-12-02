//
//  CameraReviewView.swift
//  BelloHub
//

import SwiftUI

/// The shot before it is saved (D143d): the picture as it will be kept, what kind it is in large letters with Change,
/// who can see it, and Retake and Save pinned at the bottom (one under the other when their words do not fit side by
/// side). Everything above the buttons scrolls, so nothing is behind them at any text size.
struct CameraReviewView: View {
    @Bindable var viewModel: CameraViewModel
    let shot: CapturedShot
    let pictureSize: CGSize
    /// The privacy line had no room under the live picture.
    let showsPrivacy: Bool
    let onSaved: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.md) {
                Color.clear
                    .overlay { DataImage(data: shot.data) }
                    .frame(width: pictureSize.width, height: pictureSize.height)
                    .clipped()
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text("treatmentFlow.camera.review"))
                    .accessibilityAddTraits(.isImage)
                CameraReviewChoices(
                    kind: kind, visibility: $viewModel.visibility, visibilities: viewModel.flow.allowedVisibilities,
                    needsConsent: !viewModel.flow.hasPhotoConsent, showsPrivacy: showsPrivacy
                )
                .padding(.horizontal, Spacing.gutter)
                if let failure = viewModel.flow.failure {
                    TreatmentFailureNotice(failure: failure).padding(.horizontal, Spacing.gutter)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.bottom, Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) { actions }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("treatmentFlow.camera.reviewScreen")
    }

    private var actions: some View {
        FlowBottomBar {
            FittingRow(spacing: Spacing.row, fillsWidth: true) {
                Button { Task { await viewModel.retake() } } label: { Text("treatmentFlow.camera.retake") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("treatmentFlow.camera.retakeButton")
                Button { save() } label: { Text("treatmentFlow.camera.save") }
                    .buttonStyle(.belloPrimary)
                    .buttonLoading(viewModel.flow.isProcessingPhoto)
                    .accessibilityIdentifier("treatmentFlow.camera.saveButton")
            }
        }
    }

    private var kind: Binding<PhotoKind> {
        Binding(get: { viewModel.kind }, set: { new in Task { await viewModel.choose(new) } })
    }

    private func save() {
        Task { if await viewModel.save() { onSaved() } }
    }
}
