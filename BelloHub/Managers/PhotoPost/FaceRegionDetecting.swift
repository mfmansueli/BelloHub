//
//  FaceRegionDetecting.swift
//  BelloHub
//

import CoreGraphics

/// Finds the faces in a photo, on the iPhone only: the photo never leaves it (docs/06).
protocol FaceRegionDetecting: Sendable {
    /// Empty when there is no face to find. Throws when the search itself failed.
    func faces(in photo: CGImage) async throws -> [FaceRegion]
}
