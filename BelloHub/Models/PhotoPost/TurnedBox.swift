//
//  TurnedBox.swift
//  BelloHub
//

import CoreGraphics

/// A box turned around its center, in photo units: x and y are both measured in photo widths, from the top left
/// corner, so a circle stays a circle whatever the photo's shape.
struct TurnedBox: Hashable, Sendable {
    var center: CGPoint
    var size: CGSize
    /// Radians, clockwise as the photo is seen. A client lying down has a turned face.
    var angle: CGFloat
}
