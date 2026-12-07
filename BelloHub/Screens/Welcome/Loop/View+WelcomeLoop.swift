//
//  View+WelcomeLoop.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// Puts a piece of the welcome loop at `rect` of the stage and moves it by `frame` (its track at this moment):
    /// scaled and turned about `anchor` of its own box, then moved, then placed, as the canvas's transforms did. The
    /// piece is laid out in the reader's direction; the stage around it places in design points.
    func loopPiece(
        _ rect: CGRect, _ frame: WelcomeLoopFrame = WelcomeLoopFrame(), anchor: UnitPoint = .center,
        scale: WelcomeLoopScale
    ) -> some View {
        let place = scale.place(rect)
        let pivot = scale.anchor(anchor)
        return environment(\.layoutDirection, scale.direction)
            .frame(width: place.width, height: place.height)
            .scaleEffect(x: frame.scaleX, y: frame.scaleY, anchor: pivot)
            .rotationEffect(.degrees(frame.rotation * Double(scale.across)), anchor: pivot)
            .offset(x: scale.points(frame.dx) * scale.across, y: scale.points(frame.dy))
            .opacity(frame.opacity)
            .offset(x: place.minX, y: place.minY)
    }

    /// Moves a part inside a piece by `frame` (a row of the record, a page of her phone), in the reader's direction.
    /// The part keeps the reader's direction; the move itself is worked out left to right and mirrored here, so it
    /// never depends on how a right-to-left parent treats offsets and anchors.
    func loopMoved(_ frame: WelcomeLoopFrame, anchor: UnitPoint = .center, scale: WelcomeLoopScale) -> some View {
        let pivot = scale.anchor(anchor)
        return environment(\.layoutDirection, scale.direction)
            .scaleEffect(x: frame.scaleX, y: frame.scaleY, anchor: pivot)
            .rotationEffect(.degrees(frame.rotation * Double(scale.across)), anchor: pivot)
            .offset(x: scale.points(frame.dx) * scale.across, y: scale.points(frame.dy))
            .opacity(frame.opacity)
            .environment(\.layoutDirection, .leftToRight)
    }
}
