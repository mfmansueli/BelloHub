//
//  VisitPhotosSection.swift
//  BelloHub
//

import PhotosUI
import SwiftUI

/// Photos of this visit, at any moment of the form: take one with the app's own camera (before, then after, then
/// progress, with the previous photo as a framing reference when there is one) or import one through the system
/// picker (no library permission). Each photo can change kind and who sees it; private by default.
struct VisitPhotosSection: View {
    @Bindable var viewModel: TreatmentFlowViewModel

    @State private var picked: PhotosPickerItem?
    @State private var picksPhoto = false

    static let tileWidth: CGFloat = 96
    static let tileHeight: CGFloat = 120

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("visitForm.photos").font(Typography.section).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            // The photos and the two ways to add one, as tiles of one size (the approved prototype): the next step
            // sits where the photos go. They wrap onto new lines instead of scrolling sideways, so none hides.
            FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm) {
                ForEach(viewModel.photos) { photo in tile(photo) }
                Button { viewModel.path.append(.camera(viewModel.nextPhotoKind)) } label: {
                    AddTile(icon: .camera, title: "treatmentFlow.photos.take")
                }
                .buttonStyle(ChoicePressStyle())
                .accessibilityIdentifier("treatmentFlow.photos.takeButton")
                // A button that presents the system picker (no library permission): the picker's own label closure is
                // not on the main actor, so it could not build this tile.
                Button { picksPhoto = true } label: {
                    AddTile(icon: .image, title: "visitForm.photos.gallery")
                }
                .buttonStyle(ChoicePressStyle())
                .accessibilityLabel(Text("treatmentFlow.photos.library"))
                .accessibilityIdentifier("treatmentFlow.photos.libraryButton")
            }
            if viewModel.isProcessingPhoto {
                HStack(spacing: Spacing.row) {
                    ProgressView().accessibilityHidden(true)
                    Text("treatmentFlow.photos.processing").font(Typography.meta).foregroundStyle(Palette.ink2)
                }
                .accessibilityElement(children: .combine)
            }
            Text(viewModel.hasPhotoConsent ? "treatmentFlow.photos.consent.signed" : "visitForm.photos.private")
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .accessibilityIdentifier("treatmentFlow.photos.consent")
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("treatmentFlow.photos")
        .photosPicker(isPresented: $picksPhoto, selection: $picked, matching: .images)
        .onChange(of: picked) { _, item in
            guard let item else { return }
            Task { await load(item) }
        }
    }

    private func tile(_ photo: FlowPhoto) -> some View {
        Menu {
            Picker(selection: kindBinding(photo), label: Text("treatmentFlow.photos.kind")) {
                ForEach(PhotoKind.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            Picker(selection: visibilityBinding(photo), label: Text("treatmentFlow.photos.visibility")) {
                ForEach(viewModel.allowedVisibilities, id: \.self) { Text($0.title).tag($0) }
            }
            if !viewModel.isLocked {
                Button(role: .destructive) { Task { await viewModel.deletePhoto(photo.id) } } label: {
                    Text("treatmentFlow.photos.delete")
                }
                .accessibilityIdentifier("treatmentFlow.photos.deleteButton")
            }
        } label: {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                DataImage(data: photo.data.thumbnail)
                    .frame(width: Self.tileWidth, height: Self.tileHeight)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
                Text(photo.photo.kind.title).font(Typography.footnoteStrong).foregroundStyle(Palette.ink)
            }
        }
        .accessibilityLabel(Text(photo.photo.kind.title))
        .accessibilityHint(Text("treatmentFlow.photos.options"))
        .accessibilityIdentifier("treatmentFlow.photos.row.\(photo.id.uuidString)")
    }

    private func kindBinding(_ photo: FlowPhoto) -> Binding<PhotoKind> {
        Binding(get: { photo.photo.kind }, set: { new in Task { await viewModel.setKind(new, for: photo.id) } })
    }

    private func visibilityBinding(_ photo: FlowPhoto) -> Binding<PhotoVisibility> {
        Binding(
            get: { photo.photo.visibility },
            set: { new in Task { await viewModel.setVisibility(new, for: photo.id) } }
        )
    }

    private func load(_ item: PhotosPickerItem) async {
        defer { picked = nil }
        guard let data = try? await item.loadTransferable(type: Data.self) else {
            viewModel.failure = .photo
            return
        }
        if await viewModel.addPhoto(data, kind: viewModel.nextPhotoKind) {
            // W42: the tile appears in place; VoiceOver hears it.
            viewModel.toasts.announce(TreatmentToast.photoAdded, haptic: true)
        }
    }
}

/// A dashed tile that adds a photo: the camera (the kind follows the visit: before, then after, then progress, and is
/// changed on the photo's tile, so taking a picture never starts with a choice) or the library.
private struct AddTile: View {
    let icon: Icon
    let title: LocalizedStringKey

    var body: some View {
        VStack(spacing: Spacing.xs) {
            Image(icon: icon).font(Typography.bodyStrong).accessibilityHidden(true)
            Text(title).font(Typography.footnoteStrong).multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Palette.roseText)
        .padding(Spacing.xs)
        .frame(width: VisitPhotosSection.tileWidth)
        .frame(minHeight: VisitPhotosSection.tileHeight)
        .background(
            RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                .strokeBorder(Palette.ink3, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
        )
        .contentShape(Rectangle())
    }
}
