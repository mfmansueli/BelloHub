//
//  AvatarPhotoMenuItems.swift
//  BelloHub
//

import SwiftUI

/// The items of a photo menu (PHOTO-1): View photo and Adjust framing (PHOTO-2) when there is a photo, Choose from
/// library, Take photo (when the iPhone has a camera) and, when there is a photo and the screen does not show Remove on
/// its own, Remove photo. Goes inside a system `Menu`; the screen carries the choice out with
/// `.avatarPhotoPicker(ownerID:action:)`.
struct AvatarPhotoMenuItems: View {
    let hasPhoto: Bool
    /// "home.quickAccess.photo" makes "home.quickAccess.photo.library", ".camera", ".adjust" and ".remove".
    let identifierPrefix: String
    var includesRemove = true
    /// Opens the photo full screen; the menu's first item when there is a photo (the circle itself opens the menu).
    var onView: (() -> Void)?
    let onChoose: (AvatarPhotoAction) -> Void

    var body: some View {
        if hasPhoto, let onView {
            Button(action: onView) {
                Label { Text("avatarPhoto.open") } icon: { Image(systemName: "arrow.up.left.and.arrow.down.right") }
            }
            .accessibilityIdentifier("\(identifierPrefix).view")
        }
        if hasPhoto {
            Button { onChoose(.adjust) } label: {
                Label { Text("avatarPhoto.adjust") } icon: { Image(icon: .crop) }
            }
            .accessibilityIdentifier("\(identifierPrefix).adjust")
        }
        Button { onChoose(.library) } label: {
            Label { Text("avatarPhoto.library") } icon: { Image(icon: .image) }
        }
        .accessibilityIdentifier("\(identifierPrefix).library")
        if CameraPhotoPicker.isAvailable {
            Button { onChoose(.camera) } label: {
                Label { Text("avatarPhoto.camera") } icon: { Image(icon: .camera) }
            }
            .accessibilityIdentifier("\(identifierPrefix).camera")
        }
        if hasPhoto && includesRemove {
            Button(role: .destructive) { onChoose(.remove) } label: {
                Label { Text("avatarPhoto.remove") } icon: { Image(icon: .trash) }
            }
            .accessibilityIdentifier("\(identifierPrefix).remove")
        }
    }
}
