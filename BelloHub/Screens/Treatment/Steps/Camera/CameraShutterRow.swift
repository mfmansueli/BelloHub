//
//  CameraShutterRow.swift
//  BelloHub
//

import PhotosUI
import SwiftUI

/// Under the picture (D143e): the last photo of this visit, the shutter, and Gallery. VoiceOver reads the shutter
/// first.
struct CameraShutterRow: View {
    let viewModel: CameraViewModel
    let onView: (PhotoViewerRequest) -> Void

    @State private var picksPhoto = false
    @State private var picked: PhotosPickerItem?
    @Environment(\.locale) private var locale

    private static let thumbnailSide: CGFloat = 50
    private static let edge: CGFloat = 2

    var body: some View {
        HStack(spacing: 0) {
            slot { if let photo = viewModel.lastPhoto { thumbnail(photo) } }
            Spacer(minLength: 0)
            ShutterButton(label: Text("treatmentFlow.camera.capture"), isBusy: viewModel.isTaking) {
                viewModel.takeTapped()
            }
            .disabled(!viewModel.isReady)
            .accessibilityIdentifier("treatmentFlow.camera.captureButton")
            .accessibilitySortPriority(3)
            Spacer(minLength: 0)
            slot { gallery }
        }
        .padding(.horizontal, Spacing.xl)
        .accessibilityElement(children: .contain)
        .photosPicker(isPresented: $picksPhoto, selection: $picked, matching: .images)
        .onChange(of: picked) { _, item in
            guard let item else { return }
            Task { await load(item) }
        }
    }

    /// Both sides keep their room, so the shutter stays in the middle with no photo yet. The reading order is set on
    /// what is inside: on the empty room itself it made an element with no name (the audit found it, 2026-12-02).
    private func slot(@ViewBuilder _ content: () -> some View) -> some View {
        ZStack { content() }
            .frame(width: Spacing.gloveTarget, height: Spacing.gloveTarget)
    }

    private func thumbnail(_ photo: FlowPhoto) -> some View {
        let kind = photo.photo.kind.title.resolved(in: locale)
        let label = Text(spoken: LocalizedStringResource(
            "treatmentFlow.camera.lastPhoto", defaultValue: "Last photo of this visit: \(kind)"
        ), locale: locale)
        return Button {
            onView(PhotoViewerRequest(
                clientID: viewModel.flow.clientID, photos: viewModel.flow.photos.map(\.photo), start: photo.photo
            ))
        } label: {
            DataImage(data: photo.data.thumbnail)
                .frame(width: Self.thumbnailSide, height: Self.thumbnailSide)
                .clipShape(RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                        .strokeBorder(CameraPalette.ring, lineWidth: Self.edge)
                }
                .frame(width: Spacing.gloveTarget, height: Spacing.gloveTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(ChoicePressStyle())
        .accessibilityLabel(label)
        .accessibilityShowsLargeContentViewer {
            Label { label } icon: { Image(icon: .image) }
        }
        .accessibilityIdentifier("treatmentFlow.camera.lastPhoto")
        .accessibilitySortPriority(2)
    }

    private var gallery: some View {
        GlassIconButton(icon: .image, label: Text("treatmentFlow.photos.library")) { picksPhoto = true }
            .accessibilityIdentifier("treatmentFlow.camera.galleryButton")
            .accessibilitySortPriority(1)
    }

    private func load(_ item: PhotosPickerItem) async {
        defer { picked = nil }
        viewModel.review(imported: try? await item.loadTransferable(type: Data.self))
    }
}
