//
//  AvatarOriginalChange.swift
//  BelloHub
//

import Foundation

/// What happens to the whole photo kept beside an avatar square when a new square is saved (PHOTO-2, D112).
enum AvatarOriginalChange: Equatable, Sendable {
    /// A new photo from the library or the camera, or a photo saved before originals were kept: this becomes the
    /// original, and any older one goes.
    case replace(AvatarPhotoOriginal)
    /// The square was reframed from the original already kept: the original stays as it is (it is not compressed
    /// again) and only where the square sits changes.
    case keep(crop: CGRect)
}
