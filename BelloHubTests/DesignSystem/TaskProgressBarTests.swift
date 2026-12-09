//
//  TaskProgressBarTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Testing

/// The bar's top line inside the floating dock's rounded corner (owner, 2026-12-09: the percent stood outside the
/// dock's curve). The top corner of the first line, at the dock's padding from its top, must lie inside the corner's
/// circle.
@MainActor
@Suite("TaskProgressBar")
struct TaskProgressBarTests {
    /// The dock's padding around its content (`FloatingDock`).
    private let dockPadding = Spacing.sm

    @Test("The top line's corner lies inside the dock's rounded corner")
    func topLineClearsTheDockCorner() {
        #expect(Self.isInsideCorner(leading: dockPadding + TaskProgressBar.cornerInset, top: dockPadding))
    }

    @Test("Without the inset it would not: what the owner saw")
    func withoutTheInsetItStoodOutside() {
        #expect(!Self.isInsideCorner(leading: dockPadding, top: dockPadding))
    }

    /// Whether a point measured from the dock's top-leading edge is inside its rounded shape.
    private static func isInsideCorner(leading: CGFloat, top: CGFloat) -> Bool {
        let radius = Radius.dock
        guard leading < radius, top < radius else { return true }
        let across = radius - leading
        let down = radius - top
        return across * across + down * down <= radius * radius
    }
}
