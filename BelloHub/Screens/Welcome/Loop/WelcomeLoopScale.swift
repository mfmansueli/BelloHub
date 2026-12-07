//
//  WelcomeLoopScale.swift
//  BelloHub
//

import SwiftUI

/// The welcome loop's stage at its size on this screen: one design point (`WelcomeLoopGeometry`) is `unit` points,
/// and in right to left every place and move is mirrored. The stage's pieces are laid out at their real size rather
/// than scaled as a picture, so each text is measured where it is drawn (the snapshot sweep reads them).
struct WelcomeLoopScale: Equatable {
    let unit: CGFloat
    let isRightToLeft: Bool

    /// `value` design points in points.
    func callAsFunction(_ value: CGFloat) -> CGFloat { value * unit }

    /// A design-point move from a track (a `Double`), in points.
    func points(_ value: Double) -> CGFloat { CGFloat(value) * unit }

    var direction: LayoutDirection { isRightToLeft ? .rightToLeft : .leftToRight }

    /// Moves across go the other way in right to left.
    var across: CGFloat { isRightToLeft ? -1 : 1 }

    /// `rect` of the stage, mirrored and in points.
    func place(_ rect: CGRect) -> CGRect {
        let mirrored = WelcomeLoopGeometry.mirrored(rect, isRightToLeft: isRightToLeft)
        return CGRect(
            x: mirrored.minX * unit, y: mirrored.minY * unit, width: rect.width * unit, height: rect.height * unit
        )
    }

    /// An anchor of a piece, mirrored.
    func anchor(_ anchor: UnitPoint) -> UnitPoint {
        isRightToLeft ? UnitPoint(x: 1 - anchor.x, y: anchor.y) : anchor
    }
}
