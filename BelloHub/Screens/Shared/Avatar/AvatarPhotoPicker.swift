//
//  AvatarPhotoPicker.swift
//  BelloHub
//

import PhotosUI
import SwiftUI

/// Carries out what a photo menu asked for (`AvatarPhotoMenuItems`) through `AvatarPhotoService`: the native
/// `PhotosPicker` (it runs outside the app, so no photo-library permission is asked), the system camera full screen,
/// or removing the photo. A photo that cannot be used, saved or removed says so in a toast with no picture and no
/// name in it; a saved or removed one is announced to VoiceOver, since the circle changes in place.
struct AvatarPhotoPicker: ViewModifier {
    let ownerID: UUID?
    var prefersFrontCamera = false
    @Binding var action: AvatarPhotoAction?

    @State private var picked: PhotosPickerItem?
    @Environment(AvatarPhotoService.self) private var photos: AvatarPhotoService?
    @Environment(ToastService.self) private var toasts: ToastService?

    func body(content: Content) -> some View {
        content
            .photosPicker(isPresented: isPresented(.library), selection: $picked, matching: .images)
            .fullScreenCover(isPresented: isPresented(.camera)) {
                CameraPhotoPicker(prefersFrontCamera: prefersFrontCamera) { data in
                    action = nil
                    if let data { Task { await save(data) } }
                }
                .ignoresSafeArea()
            }
            .onChange(of: picked) { _, item in
                guard let item else { return }
                Task { await load(item) }
            }
            .onChange(of: action) { _, chosen in
                guard chosen == .remove else { return }
                action = nil
                Task { await remove() }
            }
    }

    private func isPresented(_ wanted: AvatarPhotoAction) -> Binding<Bool> {
        Binding(get: { action == wanted }, set: { if !$0 && action == wanted { action = nil } })
    }

    private func load(_ item: PhotosPickerItem) async {
        defer { picked = nil }
        guard let data = try? await item.loadTransferable(type: Data.self) else {
            toasts?.show(AvatarPhotoFailure.unusable.message, kind: .problem)
            return
        }
        await save(data)
    }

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
}
