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
    let id = UUID()
    let source: Data
    /// The photo upright, at most `AvatarPhotoCropper.previewSide` on its longest side.
    let preview: CGImage
    /// The source's upright size in pixels (the preview is usually smaller).
    let pixelSize: CGSize
}
