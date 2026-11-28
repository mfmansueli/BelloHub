//
//  AvatarFramingPhoto.swift
//  BelloHub
//

import CoreGraphics
import Foundation

/// A photo ready for the Move and scale step (PHOTO-2): the bytes she picked, took or already had, which the framed
/// square is cut from at full quality, and a preview small enough to draw and zoom smoothly. Held in memory only while
/// the step is open; never written anywhere.
struct AvatarFramingPhoto: Identifiable, Sendable {
    /// Where the photo in the step comes from, which decides what Choose keeps beside the square.
    enum Origin: Equatable, Sendable {
        /// From the library or the camera.
        case new
        /// The square she saved before originals were kept: it is all there is to reframe.
        case savedSquare
        /// The original kept beside her square, and where that square sits in it.
        case savedOriginal(crop: CGRect)
    }

    let id = UUID()
    let source: Data
    /// The photo upright, at most `AvatarPhotoCropper.previewSide` on its longest side.
    let preview: CGImage
    /// The source's upright size in pixels (the preview is usually smaller).
    let pixelSize: CGSize
    var origin: Origin = .new

    /// Where the step opens: the square she saved, or centred for a new photo.
    var framing: AvatarFraming {
        guard case .savedOriginal(let crop) = origin else { return AvatarFraming(pixelSize: pixelSize) }
        return AvatarFraming(pixelSize: pixelSize, crop: crop)
    }

    /// What choosing `crop` keeps beside the new square, or nil when she reframed her photo without changing it, so
    /// nothing is saved (and the photo is not compressed again for no change).
    func originalChange(choosing crop: CGRect) -> AvatarOriginalChange? {
        switch origin {
        case .new:
            return .replace(AvatarPhotoOriginal(image: source, crop: crop))
        case .savedSquare:
            if AvatarFraming.isSameCrop(crop, framing.cropRect) { return nil }
            return .replace(AvatarPhotoOriginal(image: source, crop: crop))
        case .savedOriginal(let saved):
            if AvatarFraming.isSameCrop(crop, saved) || AvatarFraming.isSameCrop(crop, framing.cropRect) { return nil }
            return .keep(crop: crop)
        }
    }
}
