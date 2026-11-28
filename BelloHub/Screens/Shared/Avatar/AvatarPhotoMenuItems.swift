//
//  AvatarPhotoMenuItems.swift
//  BelloHub
//

import SwiftUI

/// The items of a photo menu (PHOTO-1): Choose from library, Take photo (when the iPhone has a camera) and, when there
/// is a photo and the screen does not show Remove on its own, Remove photo. Goes inside a system `Menu`; the screen
/// carries the choice out with `.avatarPhotoPicker(ownerID:action:)`.
struct AvatarPhotoMenuItems: View {
    let hasPhoto: Bool
    /// "home.quickAccess.photo" makes "home.quickAccess.photo.library", ".camera" and ".remove".
    let identifierPrefix: String
    var includesRemove = true
    let onChoose: (AvatarPhotoAction) -> Void

    var body: some View {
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
