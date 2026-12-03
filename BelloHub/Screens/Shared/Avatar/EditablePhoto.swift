//
//  EditablePhoto.swift
//  BelloHub
//

import SwiftUI

/// What makes a picture of someone the control that changes it (owner, 2026-11-28): a tap opens the system menu (View
/// photo and Adjust framing when there is one, Choose from library, Take photo, Remove photo). The picker, the Move and
/// scale step (PHOTO-2), the full-screen viewer with the zoom transition and the saving spinner come with it. The
/// caller draws the picture: the circle (`EditablePhotoAvatar`) or the record's cover (`ClientCover`).
struct EditablePhoto<Label: View>: View {
    let name: String
    /// Her profile's id or the client's; nil before it exists, when the picture is not a menu.
    let ownerID: UUID?
    /// "account.photo" makes "account.photo.library", ".camera", ".adjust", ".remove" and ".view".
    let identifier: String
    /// Her own photo opens the front camera; a client's the back one.
    var prefersFrontCamera = false
    /// The picture; true while a new photo is being saved.
    @ViewBuilder let label: (_ isSaving: Bool) -> Label

    @State private var action: AvatarPhotoAction?
    @State private var showsPhoto = false
    @Namespace private var transition
    @Environment(AvatarPhotoService.self) private var photos: AvatarPhotoService?

    private var hasPhoto: Bool {
        guard let ownerID, let photos else { return false }
        return photos.hasPhoto(ownerID)
    }

    private var isSaving: Bool {
        guard let ownerID, let photos else { return false }
        return photos.isSaving(ownerID)
    }

    var body: some View {
        if let ownerID, photos != nil {
            Menu {
                AvatarPhotoMenuItems(
                    hasPhoto: hasPhoto, identifierPrefix: identifier,
                    onView: { showsPhoto = true }, onChoose: { action = $0 }
                )
            } label: {
                label(isSaving)
            }
            .disabled(isSaving)
            .matchedTransitionSource(id: ownerID, in: transition)
            .frame(minWidth: Spacing.touchTarget, minHeight: Spacing.touchTarget)
            .accessibilityLabel(Text(hasPhoto ? "avatarPhoto.change" : "avatarPhoto.add"))
            .accessibilityIdentifier(identifier)
            .avatarPhotoPicker(ownerID: ownerID, prefersFrontCamera: prefersFrontCamera, action: $action)
            .belloFullScreenCover(isPresented: $showsPhoto) {
                AvatarPhotoViewer(ownerID: ownerID, name: name)
                    .navigationTransition(.zoom(sourceID: ownerID, in: transition))
            }
        } else {
            label(isSaving)
        }
    }
}
