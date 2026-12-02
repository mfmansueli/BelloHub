//
//  PostRendering.swift
//  BelloHub
//

import CoreGraphics
import SwiftUI

/// Everything the post editor does to pixels, in memory: no file, no photo library, no network. (Photos is
/// `PhotoLibrarySaving`, which only ever gets what this drew.)
@MainActor
protocol PostRendering {
    /// The photo, upright, ready to draw.
    func photo(from data: Data) async throws -> CGImage
    /// The same photo with `areas` blurred beyond recognition.
    func hiding(_ areas: [HiddenArea], in photo: CGImage) async throws -> CGImage
    /// The finished post: `post` drawn at `size` pixels, as a JPEG with no metadata.
    func jpeg(of post: some View, size: CGSize) throws -> Data
}
