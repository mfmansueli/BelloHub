//
//  VisitPhotosSection.swift
//  BelloHub
//

import PhotosUI
import SwiftUI

/// Photos of this visit, at any moment of the form (D163, R7): the before and the after as two tiles, the others (a
/// third photo, progress) under them, then the gallery. A photo comes from the app's own camera, with the previous
/// photo as a framing reference when there is one, or from the system picker (no library permission). Each photo can
/// change kind and who sees it; private by default.
struct VisitPhotosSection: View {
    @Bindable var viewModel: TreatmentFlowViewModel

    @State private var picked: PhotosPickerItem?
    @State private var picksPhoto = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale
    @ScaledMetric(relativeTo: .caption) private var side = PhotoKindBadge.minimumTileSide

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: Spacing.row) { pairTiles }
            } else {
                HStack(alignment: .top, spacing: Spacing.row) { pairTiles }
            }
            if !others.isEmpty {
                FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm) {
                    ForEach(others) { photo in menu(photo) { small(photo) } }
                }
            }
            links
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

    // MARK: - Tiles

    @ViewBuilder
    private var pairTiles: some View {
        pairTile(.before, photo: pair.before)
        pairTile(.after, photo: pair.after)
    }

    private var pair: (before: FlowPhoto?, after: FlowPhoto?) {
        (viewModel.photos.last { $0.photo.kind == .before }, viewModel.photos.last { $0.photo.kind == .after })
    }

    /// Every photo that is not one of the two big ones.
    private var others: [FlowPhoto] {
        viewModel.photos.filter { $0.id != pair.before?.id && $0.id != pair.after?.id }
    }

    /// The kind the first empty tile takes; nil once both are there.
    private var firstEmpty: PhotoKind? {
        if pair.before == nil { return .before }
        return pair.after == nil ? .after : nil
    }

    @ViewBuilder
    private func pairTile(_ kind: PhotoKind, photo: FlowPhoto?) -> some View {
        if let photo {
            menu(photo) { VisitPhotoTile(kind: kind, data: photo.data.thumbnail) }
                .frame(maxWidth: .infinity)
        } else {
            Button { viewModel.cameraKind = kind } label: { VisitPhotoTile(kind: kind, data: nil) }
                .buttonStyle(ChoicePressStyle())
                .frame(maxWidth: .infinity)
                .accessibilityLabel(Text(verbatim: SpokenLabel.join([
                    LocalizedStringResource("treatmentFlow.photos.take").resolved(in: locale),
                    kind.title.resolved(in: locale)
                ], locale: locale)))
                .accessibilityIdentifier(
                    kind == firstEmpty ? "treatmentFlow.photos.takeButton"
                        : "treatmentFlow.photos.takeButton.\(kind.rawValue)"
                )
        }
    }

    /// The gallery always, and the camera once both tiles hold a photo.
    private var links: some View {
        FlowLayout(spacing: Spacing.md, lineSpacing: 0) {
            // A button that presents the system picker (no library permission): the picker's own label closure is not
            // on the main actor, so it could not build this label.
            Button { picksPhoto = true } label: {
                Label { Text("visitForm.photos.gallery") } icon: { Image(icon: .image) }
            }
            .buttonStyle(.belloLink)
            .accessibilityLabel(Text("treatmentFlow.photos.library"))
            .accessibilityIdentifier("treatmentFlow.photos.libraryButton")
            if viewModel.registerOffer == .voiceAndManual, !viewModel.isLocked {
                Button { viewModel.startListening() } label: {
                    Label { Text("visitForm.dictate") } icon: { Image(icon: .mic) }
                }
                .buttonStyle(.belloLink)
                .accessibilityIdentifier("treatmentFlow.register.voiceButton")
            }
            if firstEmpty == nil {
                Button { viewModel.cameraKind = viewModel.nextPhotoKind } label: {
                    Label { Text("treatmentFlow.photos.take") } icon: { Image(icon: .camera) }
                }
                .buttonStyle(.belloLink)
                .accessibilityIdentifier("treatmentFlow.photos.takeButton")
            }
        }
    }

    private func small(_ photo: FlowPhoto) -> some View {
        DataImage(data: photo.data.thumbnail)
            .frame(width: side, height: side)
            .clipShape(RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
            .overlay(alignment: .bottomLeading) { PhotoKindBadge(text: Text(photo.photo.kind.title)) }
    }

    private func menu(_ photo: FlowPhoto, @ViewBuilder label: () -> some View) -> some View {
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
            label()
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
