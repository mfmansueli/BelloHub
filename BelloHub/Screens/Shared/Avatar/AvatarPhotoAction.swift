//
//  AvatarPhotoAction.swift
//  BelloHub
//

/// What she chose in a photo menu: a new photo from the system photo picker or the system camera, or removing the one
/// there is. `.avatarPhotoPicker(ownerID:action:)` carries it out.
enum AvatarPhotoAction: String, Identifiable {
    case library
    case camera
    case remove

    var id: String { rawValue }
}
