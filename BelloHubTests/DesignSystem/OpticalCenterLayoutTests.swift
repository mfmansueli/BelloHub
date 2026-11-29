//
//  OpticalCenterLayoutTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// Fixed-height boxes stand in for a notice (the header) and an empty state (the block).
@MainActor
@Suite("OpticalCenterLayout")
struct OpticalCenterLayoutTests {
    private func box(width: CGFloat? = nil, height: CGFloat) -> some View {
        Color.clear.frame(width: width, height: height)
    }

    private func isClose(_ lhs: CGFloat, _ rhs: CGFloat) -> Bool {
        abs(lhs - rhs) <= 1
    }

    @Test("The block sits a touch above the middle of the free height")
    func blockAboveMiddle() throws {
        let probe = LayoutProbe()
        let layout = OpticalCenterLayout(minHeight: 600, spacing: 12) { box(height: 100).probe("block", in: probe) }
        probe.render(layout.probe("screen", in: probe), width: 300)
        let screen = try #require(probe.frames["screen"])
        let block = try #require(probe.frames["block"])
        #expect(screen.height == 600)
        // 500 pt free: 40 % above, 60 % below.
        #expect(isClose(block.minY - screen.minY, 200), "block at \(block.minY - screen.minY)")
        #expect(block.midY < screen.midY)
    }

    @Test("A header stays on top and the block is centered in the height under it")
    func headerStaysOnTop() throws {
        let probe = LayoutProbe()
        let layout = OpticalCenterLayout(minHeight: 600, spacing: 12) {
            box(height: 50).probe("header", in: probe)
            box(height: 100).probe("block", in: probe)
        }
        probe.render(layout.probe("screen", in: probe), width: 300)
        let screen = try #require(probe.frames["screen"])
        let header = try #require(probe.frames["header"])
        let block = try #require(probe.frames["block"])
        #expect(header.minY == screen.minY)
        // Under the header and its gap: 600 - 62 - 100 = 438 free, 40 % of it above the block.
        #expect(isClose(block.minY - screen.minY, 62 + 438 * 0.4), "block at \(block.minY - screen.minY)")
    }

    @Test("With a probe first, its height is the minimum and it takes no place in the stack")
    func probeSetsTheHeight() throws {
        let probe = LayoutProbe()
        let layout = OpticalCenterLayout(spacing: 12, measuresWithFirst: true) {
            box(height: 600)
            box(height: 100).probe("block", in: probe)
        }
        probe.render(layout.probe("screen", in: probe), width: 300)
        let screen = try #require(probe.frames["screen"])
        let block = try #require(probe.frames["block"])
        #expect(screen.height == 600)
        #expect(isClose(block.minY - screen.minY, 200), "block at \(block.minY - screen.minY)")
    }

    @Test("A header with nothing to show takes no gap, as in a stack")
    func emptyHeaderTakesNoGap() throws {
        let probe = LayoutProbe()
        let layout = OpticalCenterLayout(minHeight: 600, spacing: 12, centersLast: false) {
            box(height: 0).probe("header", in: probe)
            box(height: 100).probe("block", in: probe)
        }
        probe.render(layout.probe("screen", in: probe), width: 300)
        let screen = try #require(probe.frames["screen"])
        let block = try #require(probe.frames["block"])
        #expect(block.minY == screen.minY, "block at \(block.minY - screen.minY)")
    }

    @Test("Taller than the screen (the largest text sizes): a plain stack, so the scroll view scrolls")
    func tallContentStacks() throws {
        let probe = LayoutProbe()
        let layout = OpticalCenterLayout(minHeight: 300, spacing: 12) {
            box(height: 50).probe("header", in: probe)
            box(height: 400).probe("block", in: probe)
        }
        probe.render(layout.probe("screen", in: probe), width: 300)
        let screen = try #require(probe.frames["screen"])
        let block = try #require(probe.frames["block"])
        #expect(screen.height == 462)
        #expect(block.minY - screen.minY == 62)
    }

    @Test("Centering off: every child stacks from the top")
    func centeringOff() throws {
        let probe = LayoutProbe()
        let layout = OpticalCenterLayout(minHeight: 600, spacing: 12, centersLast: false) {
            box(height: 100).probe("block", in: probe)
        }
        probe.render(layout.probe("screen", in: probe), width: 300)
        let screen = try #require(probe.frames["screen"])
        let block = try #require(probe.frames["block"])
        #expect(block.minY == screen.minY)
    }

    @Test("Right to left: a narrow header starts at the right edge, like a stack's leading edge")
    func rightToLeft() throws {
        let probe = LayoutProbe()
        let layout = OpticalCenterLayout(minHeight: 400, spacing: 12) {
            box(width: 100, height: 20).probe("header", in: probe)
            box(height: 100).probe("block", in: probe)
        }
        probe.render(layout.probe("screen", in: probe).environment(\.layoutDirection, .rightToLeft), width: 300)
        let screen = try #require(probe.frames["screen"])
        let header = try #require(probe.frames["header"])
        #expect(
            header.maxX == screen.maxX,
            "header at \(header.minX)...\(header.maxX) in \(screen.minX)...\(screen.maxX)"
        )
    }

    @Test("No free height leaves no offset", arguments: [CGFloat(-40), 0])
    func noFreeHeight(free: CGFloat) {
        #expect(OpticalCenterLayout.blockOffset(free: free) == 0)
    }
}
