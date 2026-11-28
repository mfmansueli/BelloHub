//
//  AvatarPhotoPicker.swift
//  BelloHub
//

import PhotosUI
import SwiftUI

/// Carries out what a photo menu asked for (`AvatarPhotoMenuItems`) through `AvatarPhotoService`: the native
/// `PhotosPicker` (it runs outside the app, so no photo-library permission is asked), the system camera full screen,
/// reframing the photo she has, or removing it. A photo from the library or the camera, and the one she reframes, go
/// through the same Move and scale step (`AvatarFramingView`, PHOTO-2) before anything is saved; the camera and the
/// step share one full-screen cover, so a photo she took slides straight into framing. A photo that cannot be used,
/// saved or removed says so in a toast with no picture and no name in it; a saved or removed one is announced to
/// VoiceOver, since the circle changes in place.
struct AvatarPhotoPicker: ViewModifier {
    let ownerID: UUID?
    var prefersFrontCamera = false
    @Binding var action: AvatarPhotoAction?

    @State private var picked: PhotosPickerItem?
    @State private var stage: Stage?
    /// The photo the framing step shows; read again for every `Source`.
    @State private var prepared: AvatarFramingPhoto?
    @Environment(AvatarPhotoService.self) private var photos: AvatarPhotoService?
    @Environment(ToastService.self) private var toasts: ToastService?

    func body(content: Content) -> some View {
        content
            .photosPicker(isPresented: isPickingFromLibrary, selection: $picked, matching: .images)
            .fullScreenCover(isPresented: isShowingCover) { cover }
            .onChange(of: picked) { _, item in
                guard let item else { return }
                picked = nil
                stage = .framing(.picked(item))
            }
            .onChange(of: action) { _, chosen in
                switch chosen {
                case .camera: stage = .camera
                case .adjust: stage = .framing(.stored)
                case .remove: Task { await remove() }
                case .library, nil: return
                }
                action = nil
            }
    }

    // MARK: - Cover

    @ViewBuilder
    private var cover: some View {
        switch stage {
        case .camera:
            CameraPhotoPicker(prefersFrontCamera: prefersFrontCamera) { data in
                stage = data.map { .framing(.taken($0)) }
            }
            .ignoresSafeArea()
        case .framing(let source):
            AvatarFramingView(photo: prepared, onCancel: close) { rect in choose(rect, source: source) }
                .task(id: source) { await prepare(source) }
        case nil:
            EmptyView()
        }
    }

    private var isPickingFromLibrary: Binding<Bool> {
        Binding(get: { action == .library }, set: { if !$0 && action == .library { action = nil } })
    }

    private var isShowingCover: Binding<Bool> {
        Binding(get: { stage != nil }, set: { if !$0 { close() } })
    }

    // MARK: - Framing

    /// Reads the photo for the step. The task is cancelled when she closes the step, so a photo that arrives late
    /// never reopens it.
    private func prepare(_ source: Source) async {
        prepared = nil
        var data: Data?
        switch source {
        case .picked(let item): data = try? await item.loadTransferable(type: Data.self)
        case .taken(let bytes): data = bytes
        case .stored: if let ownerID { data = await photos?.photoData(for: ownerID) }
        }
        var photo: AvatarFramingPhoto?
        if let data { photo = await AvatarPhotoCropper.prepare(data) }
        guard !Task.isCancelled else { return }
        guard let photo else {
            close()
            toasts?.show(AvatarPhotoFailure.unusable.message, kind: .problem)
            return
        }
        prepared = photo
    }

    /// Closes the step at once and saves the framed square; the circle shows the saving spinner meanwhile.
    /// Reframing the photo she has without moving it saves nothing, so the photo is not compressed again for no
    /// change.
    private func choose(_ rect: CGRect, source: Source) {
        guard let photo = prepared else { return }
        close()
        if source == .stored && AvatarFraming.isWholePhoto(rect) { return }
        Task {
            guard let square = try? await AvatarPhotoCropper.crop(photo.source, to: rect) else {
                toasts?.show(AvatarPhotoFailure.unusable.message, kind: .problem)
                return
            }
            await save(square)
        }
    }

    private func close() {
        stage = nil
        prepared = nil
    }

    // MARK: - Saving

    private func save(_ data: Data) async {
        guard let ownerID, let photos else { return }
        do {
            try await photos.setPhoto(data, for: ownerID)
            toasts?.announce(
                String(interface: LocalizedStringResource("toast.avatarPhoto.saved", defaultValue: "Photo saved")),
                haptic: true
            )
        } catch {
            toasts?.show(error.message, kind: .problem)
        }
    }

    private func remove() async {
        guard let ownerID, let photos else { return }
        do {
            try await photos.removePhoto(for: ownerID)
            toasts?.announce(
                String(interface: LocalizedStringResource("toast.avatarPhoto.removed", defaultValue: "Photo removed")),
                haptic: true
            )
        } catch {
            toasts?.show(error.message, kind: .problem)
        }
    }

    // MARK: - Types

    /// What the full-screen cover shows.
    private enum Stage: Equatable {
        /// The system camera; the photo she takes goes on to framing in the same cover.
        case camera
        case framing(Source)
    }

    /// Where the photo being framed comes from.
    private enum Source: Equatable {
        case picked(PhotosPickerItem)
        case taken(Data)
        /// The photo she already has (Adjust framing).
        case stored
    }
}
