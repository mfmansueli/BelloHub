//
//  AvatarPhotoOriginal.swift
//  BelloHub
//

import Foundation

/// The whole photo an avatar square was framed from (PHOTO-2, D112), and where the square sits in it, so Adjust
/// framing can open the whole photo where she left it and zoom out past the square, as Contacts does. Kept in the
/// vault next to the square, sealed like it, and only for that: it never leaves the iPhone and her private iCloud, is
/// never published (the booking page uses the square, `PagePhotoReader`) and goes whenever the square goes.
struct AvatarPhotoOriginal: Equatable, Sendable {
    /// The longest side the original is kept at: enough to reframe a face sharply, a fraction of a 48 MP photo.
    static let longestSide = 2048

    /// The photo as JPEG. When saved through `AvatarPhotoService` it is at most `longestSide` pixels, upright, with
    /// no metadata (the treatment photo pipeline, `ImageIOPhotoProcessing`).
    let image: Data
    /// The square as fractions of the photo's upright width and height, top-left origin (an `AvatarFraming.cropRect`).
    let crop: CGRect
}
