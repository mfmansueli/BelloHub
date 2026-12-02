//
//  BrushStroke.swift
//  BelloHub
//

import CoreGraphics
import Foundation

/// One stroke of the brush on one photo, in photo units (`TurnedBox`). It belongs to the photo and not to the post,
/// so it stays on the same spot when she changes the template or the format.
struct BrushStroke: Hashable, Sendable {
    let photoID: UUID
    var points: [CGPoint]
    var width: CGFloat
}
