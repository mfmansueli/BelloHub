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
/// step share one full-screen cover, so a photo she took slides straight into framing. The whole photo is kept beside
/// the square (`AvatarPhotoOriginal`), so reframing opens it where she left it and can zoom out past the square. A
/// photo that cannot be used, saved or removed says so in a toast with no picture and no name in it; a saved or removed
/// one is announced to VoiceOver, since the circle changes in place.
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
            .belloFullScreenCover(isPresented: isShowingCover) { cover }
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
            AvatarFramingView(photo: prepared, onCancel: close, onChoose: choose)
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
        var photo: AvatarFramingPhoto?
        switch source {
        case .picked(let item):
            if let data = try? await item.loadTransferable(type: Data.self) {
                photo = await AvatarPhotoCropper.prepare(data)
            }
        case .taken(let bytes):
            photo = await AvatarPhotoCropper.prepare(bytes)
        case .stored:
            photo = await storedPhoto()
        }
        guard !Task.isCancelled else { return }
        guard let photo else {
            close()
            toasts?.show(AvatarPhotoFailure.unusable.message, kind: .problem)
            return
        }
        prepared = photo
    }

    /// Her kept original, framed where she left it; the square itself for a photo saved before originals were kept.
    private func storedPhoto() async -> AvatarFramingPhoto? {
        guard let ownerID, let photos else { return nil }
        if let original = await photos.original(for: ownerID) {
            return await AvatarPhotoCropper.prepare(original.image, origin: .savedOriginal(crop: original.crop))
        }
        guard let square = await photos.photoData(for: ownerID) else { return nil }
        return await AvatarPhotoCropper.prepare(square, origin: .savedSquare)
    }

    /// Closes the step at once and saves the framed square with the photo it was framed from; the circle shows the
    /// saving spinner meanwhile. Reframing the photo she has without changing it saves nothing
    /// (`AvatarFramingPhoto.originalChange`).
    private func choose(_ rect: CGRect) {
        guard let photo = prepared else { return }
        close()
        guard let original = photo.originalChange(choosing: rect) else { return }
        Task {
            guard let square = try? await AvatarPhotoCropper.crop(photo.source, to: rect) else {
                toasts?.show(AvatarPhotoFailure.unusable.message, kind: .problem)
                return
            }
            await save(square, original: original)
        }
    }

    private func close() {
        stage = nil
        prepared = nil
    }

    // MARK: - Saving

    private func save(_ data: Data, original: AvatarOriginalChange) async {
        guard let ownerID, let photos else { return }
        do {
            try await photos.setPhoto(data, for: ownerID, original: original)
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
        /// The photo she already has (Adjust framing): its kept original, or the square.
        case stored
    }
}
