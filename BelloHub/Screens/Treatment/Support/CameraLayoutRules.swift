//
//  CameraLayoutRules.swift
//  BelloHub
//

import CoreGraphics

/// The sizes of the camera screen (D143b): the 3:4 picture always takes the full width, at every text size and on every
/// iPhone; what is left under it decides where the privacy line goes (D143h).
enum CameraLayoutRules {
    /// The shutter's height, which must always fit under the picture.
    static let shutterRow: CGFloat = 80
    /// The room under the picture from which the privacy line also fits there, on two lines in the longest language.
    static let privacyRoom: CGFloat = 160

    /// The picture in the room between the top bar and the home indicator. It is narrower than the screen only where
    /// the full width would push the shutter off it: an iPad window that is wider than tall, never an iPhone.
    static func preview(in room: CGSize) -> CGSize {
        let height = min(room.width * 4 / 3, max(room.height - shutterRow, 0))
        return CGSize(width: height * 3 / 4, height: height)
    }

    /// The picture on the review: full width too, but it gives way so the choices under it and the buttons stay in
    /// view, never under half its size (at the largest text sizes the choices then scroll).
    static func reviewPicture(in room: CGSize, choices: CGFloat, buttons: CGFloat) -> CGSize {
        let full = preview(in: room)
        let height = min(full.height, max(full.height / 2, room.height - choices - buttons))
        return CGSize(width: height * 3 / 4, height: height)
    }

    /// Whether the privacy line sits under the picture; otherwise Review shows it.
    static func showsPrivacy(in room: CGSize, isAccessibilitySize: Bool) -> Bool {
        !isAccessibilitySize && room.height - preview(in: room).height >= privacyRoom
    }
}
