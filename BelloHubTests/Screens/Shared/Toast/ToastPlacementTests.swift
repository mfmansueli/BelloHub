//
//  ToastPlacementTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Testing

@Suite("ToastPlacement")
struct ToastPlacementTests {
    @Test("The pill keeps 96 pt from the bottom of the screen, with or without a home indicator",
          arguments: [CGFloat(0), 34])
    func clearsTheTabBar(safeArea: CGFloat) {
        let padding = ToastPlacement.padding(safeArea: safeArea, inPresentation: false)
        #expect(padding + safeArea == 96)
    }

    @Test("In a sheet it keeps 118 pt, above its one button")
    func clearsTheSheetButton() {
        let padding = ToastPlacement.padding(safeArea: 34, inPresentation: true)
        #expect(padding + 34 == 118)
    }

    @Test("Over a floating dock it floats above the dock, not over its button")
    func clearsTheDock() {
        let padding = ToastPlacement.padding(safeArea: 34, inPresentation: false, dock: 150)
        #expect(padding == 150 + ToastPlacement.dockGap)
    }

    @Test("A low dock keeps the usual place")
    func lowDock() {
        #expect(ToastPlacement.padding(safeArea: 34, inPresentation: false, dock: 40) + 34 == 96)
    }

    @Test("Over the keyboard it sits right above it")
    func keyboard() {
        #expect(ToastPlacement.padding(safeArea: 336, inPresentation: false) == Spacing.md)
    }
}
