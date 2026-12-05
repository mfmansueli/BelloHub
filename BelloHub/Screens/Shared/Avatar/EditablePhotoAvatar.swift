//
//  EditablePhotoAvatar.swift
//  BelloHub
//

import SwiftUI

/// The one way to change a photo (owner, 2026-11-28): wherever her own circle or a client's circle is shown big enough
/// to tap on purpose (Quick access, More, Account, the client record, Edit client), the circle itself is the control.
/// A tap opens the system menu: View photo and Adjust framing (when there is one), Choose from library, Take photo,
/// Remove photo. The picker, the Move and scale step (PHOTO-2), the full-screen viewer with the zoom transition and the
/// saving spinner come with it (`EditablePhoto`), so no screen builds its own button or note.
struct EditablePhotoAvatar: View {
    let name: String
    /// Her profile's id or the client's; nil before it exists, when the circle shows the initials and is not a menu.
    let ownerID: UUID?
    var size: CGFloat = 64
    /// "account.photo" makes "account.photo.library", ".camera", ".adjust", ".remove" and ".view".
    let identifier: String
    /// Her own photo opens the front camera; a client's the back one.
    var prefersFrontCamera = false

    var body: some View {
        EditablePhoto(
            name: name, ownerID: ownerID, identifier: identifier, prefersFrontCamera: prefersFrontCamera
        ) { isSaving in
            PhotoAvatar(name: name, ownerID: ownerID, size: size)
                .overlay { if isSaving { ProgressView() } }
        }
    }
}
