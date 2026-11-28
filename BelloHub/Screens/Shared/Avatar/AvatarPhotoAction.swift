//
//  AvatarPhotoAction.swift
//  BelloHub
//

/// What she chose in a photo menu: a new photo from the system photo picker or the system camera, framing the one she
/// has again (PHOTO-2), or removing it. `.avatarPhotoPicker(ownerID:action:)` carries it out.
enum AvatarPhotoAction: String, Identifiable {
    case library
    case camera
    case adjust
    case remove

    var id: String { rawValue }
}
