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
        #expect(ToastPlacement.padding(safeArea: safeArea) + safeArea == ToastPlacement.clearance)
    }

    @Test("Over the keyboard it sits right above it")
    func keyboard() {
        #expect(ToastPlacement.padding(safeArea: 336) == Spacing.md)
    }
}
