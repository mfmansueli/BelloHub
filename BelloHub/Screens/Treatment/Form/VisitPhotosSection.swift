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
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    static let tileWidth = PhotoAddTile.tileWidth
    static let tileHeight = PhotoAddTile.tileHeight

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            SectionHeader("visitForm.photos", placement: .inline)
            // The photos and the two ways to add one, as tiles of one size (the approved prototype): the next step
            // sits where the photos go. They wrap onto new lines instead of scrolling sideways, so none hides.
            // At the accessibility sizes the two ways to add one are full-width rows under the photos (D139e).
            if PhotoAddTile.isRow(dynamicTypeSize) {
                if !viewModel.photos.isEmpty {
                    FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm) {
                        ForEach(viewModel.photos) { photo in tile(photo) }
                    }
                }
                VStack(spacing: Spacing.sm) { addButtons }
            } else {
                FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm) {
                    ForEach(viewModel.photos) { photo in tile(photo) }
                    addButtons
                }
            }
            if viewModel.isProcessingPhoto {
                HStack(spacing: Spacing.row) {
                    ProgressView().accessibilityHidden(true)
                    Text("treatmentFlow.photos.processing").font(Typography.meta).foregroundStyle(Palette.ink2)
                }
                .accessibilityElement(children: .combine)
            }
            if viewModel.hasPhotoConsent {
                Text("treatmentFlow.photos.consent.signed")
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("treatmentFlow.photos.consent")
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("treatmentFlow.photos")
        .photosPicker(isPresented: $picksPhoto, selection: $picked, matching: .images)
        .onChange(of: picked) { _, item in
            guard let item else { return }
            Task { await load(item) }
        }
    }

    @ViewBuilder
    private var addButtons: some View {
        Button { viewModel.cameraKind = viewModel.nextPhotoKind } label: {
            PhotoAddTile(icon: .camera, title: Text("treatmentFlow.photos.take"))
        }
        .buttonStyle(ChoicePressStyle())
        .accessibilityIdentifier("treatmentFlow.photos.takeButton")
        // A button that presents the system picker (no library permission): the picker's own label closure is not on
        // the main actor, so it could not build this tile.
        Button { picksPhoto = true } label: {
            PhotoAddTile(icon: .image, title: Text("visitForm.photos.gallery"))
        }
        .buttonStyle(ChoicePressStyle())
        .accessibilityLabel(Text("treatmentFlow.photos.library"))
        .accessibilityIdentifier("treatmentFlow.photos.libraryButton")
    }

    private func tile(_ photo: FlowPhoto) -> some View {
        Menu {
            Picker(selection: kindBinding(photo), label: Text("treatmentFlow.photos.kind")) {
                ForEach(PhotoKind.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            Picker(selection: visibilityBinding(photo), label: Text("treatmentFlow.photos.visibility")) {
                ForEach(PhotoVisibility.allCases, id: \.self) { Text($0.title).tag($0) }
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
                    .clipShape(RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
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
        if await viewModel.addPhoto(data, kind: viewModel.nextPhotoKind, isImported: true) {
            // W42: the tile appears in place; VoiceOver hears it.
            viewModel.toasts.announce(TreatmentToast.photoAdded, haptic: true)
        }
    }
}
