//
//  AvatarFramingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import SwiftUI
import Testing

@Suite("AvatarFraming")
struct AvatarFramingTests {
    private static let tolerance: CGFloat = 0.0001

    private func makeFraming(width: CGFloat = 4000, height: CGFloat = 3000) -> AvatarFraming {
        AvatarFraming(pixelSize: CGSize(width: width, height: height))
    }

    private func isClose(_ lhs: CGFloat, _ rhs: CGFloat) -> Bool {
        abs(lhs - rhs) < Self.tolerance
    }

    private func isInsidePhoto(_ rect: CGRect) -> Bool {
        rect.minX >= -Self.tolerance && rect.minY >= -Self.tolerance
            && rect.maxX <= 1 + Self.tolerance && rect.maxY <= 1 + Self.tolerance
    }

    @Test("At first the photo's shorter side fills the circle and the circle frames its centre")
    func startsCentred() {
        let framing = makeFraming()

        #expect(framing.zoom == 1)
        #expect(isClose(framing.size.width, 4.0 / 3) && framing.size.height == 1)
        let crop = framing.cropRect
        #expect(isClose(crop.minX, 0.125) && isClose(crop.minY, 0))
        #expect(isClose(crop.width, 0.75) && isClose(crop.height, 1))
    }

    @Test("The photo stops where the circle meets its edge, so the square never has an empty corner")
    func neverLeavesEmptySpace() {
        let framing = makeFraming()

        let right = framing.moved(by: CGSize(width: 10, height: 10))
        #expect(isClose(right.offset.width, 1.0 / 6) && right.offset.height == 0)
        #expect(isClose(right.cropRect.minX, 0), "moving the photo right shows its left edge")
        let left = framing.moved(by: CGSize(width: -10, height: 0))
        #expect(isClose(left.cropRect.maxX, 1))
        #expect(isInsidePhoto(left.cropRect) && isInsidePhoto(right.cropRect))
    }

    @Test("Zoom stays between the whole circle and the deepest zoom the kept original allows")
    func zoomIsBounded() {
        let framing = makeFraming()

        #expect(framing.zoomed(by: 0.2).zoom == 1)
        #expect(framing.zoomed(by: 100).zoom == framing.maximumZoom)
        #expect(framing.maximumZoom == 3, "kept at 2048 x 1536, the shorter side holds three 512 px squares")
        #expect(AvatarFraming(pixelSize: CGSize(width: 8000, height: 8000)).maximumZoom == 4)
    }

    @Test("A small photo zooms less, so the saved square keeps at least 512 px", arguments: [
        (CGSize(width: 1024, height: 1024), CGFloat(2)), (CGSize(width: 400, height: 300), CGFloat(1)),
        (CGSize(width: 1536, height: 2048), CGFloat(3))
    ])
    func smallPhotoZoomsLess(pixels: CGSize, deepest: CGFloat) {
        let framing = AvatarFraming(pixelSize: pixels)

        #expect(framing.maximumZoom == deepest)
        let zoomed = framing.zoomed(by: 100)
        #expect(zoomed.cropRect.width * pixels.width >= AvatarFraming.smallestSavedSide - 1
            || pixels.width < AvatarFraming.smallestSavedSide)
    }

    @Test("Zooming around a point keeps that point of the photo under the fingers")
    func zoomKeepsAnchor() {
        let framing = makeFraming()
        let anchor = CGPoint(x: 0.3, y: 0.2)

        let zoomed = framing.zoomed(to: 2, around: anchor)

        #expect(zoomed.zoom == 2)
        // The photo point under the anchor, in the photo's own units (diameters at zoom 1, from its centre).
        let before = (x: (anchor.x - framing.offset.width) / framing.zoom, y: (anchor.y - framing.offset.height) / 1)
        let after = (x: (anchor.x - zoomed.offset.width) / zoomed.zoom, y: (anchor.y - zoomed.offset.height) / 2)
        #expect(isClose(before.x, after.x) && isClose(before.y, after.y))
    }

    @Test("Zooming out pulls the photo back, so it still covers the circle")
    func zoomOutClamps() {
        let framing = makeFraming().zoomed(to: 3).moved(by: CGSize(width: 5, height: -5))

        let whole = framing.zoomed(to: 1)

        #expect(whole.offset.height == 0)
        #expect(abs(whole.offset.width) <= 1.0 / 6 + Self.tolerance)
        #expect(isInsidePhoto(whole.cropRect))
    }

    @Test("Whatever the gestures, the framed square stays inside the photo and square")
    func cropAlwaysInside() {
        let adjustments = [
            AvatarFraming.Adjustment(
                magnification: 3, anchor: CGPoint(x: 0.5, y: -0.5), translation: CGSize(width: 2, height: 0)
            ),
            AvatarFraming.Adjustment(magnification: 0.1, anchor: .zero, translation: CGSize(width: -3, height: 3)),
            AvatarFraming.Adjustment(magnification: 7, anchor: CGPoint(x: -0.4, y: 0.4), translation: .zero)
        ]
        let sizes = [
            CGSize(width: 4000, height: 3000), CGSize(width: 1080, height: 1920), CGSize(width: 900, height: 900)
        ]
        for pixels in sizes {
            var framing = AvatarFraming(pixelSize: pixels)
            for adjustment in adjustments {
                framing = framing.adjusted(by: adjustment)
                let crop = framing.cropRect
                #expect(isInsidePhoto(crop))
                #expect(isClose(crop.width * pixels.width, crop.height * pixels.height), "square in pixels")
            }
        }
    }

    @Test("A double tap zooms in towards the tapped point; a second one goes back to the whole circle")
    func doubleTap() {
        let framing = makeFraming()

        let zoomed = framing.toggledZoom(around: CGPoint(x: 0.2, y: 0))
        #expect(zoomed.zoom == AvatarFraming.doubleTapZoom)
        #expect(zoomed.cropRect.midX > framing.cropRect.midX, "the tapped side comes closer")

        let back = zoomed.toggledZoom(around: CGPoint(x: -0.4, y: 0.4))
        #expect(back.zoom == 1 && !back.isZoomed)
        #expect(AvatarFraming(pixelSize: CGSize(width: 400, height: 400)).toggledZoom(around: .zero).zoom == 1)
    }

    @Test("VoiceOver zooms by a step and moves by a tenth of the circle; a move that cannot happen is not offered")
    func voiceOverSteps() {
        let framing = makeFraming()

        #expect(framing.stepped(in: true).zoom == AvatarFraming.zoomStep)
        #expect(framing.stepped(in: true).stepped(in: false).zoom == 1)
        #expect(!framing.canMove(.up) && !framing.canMove(.down), "a landscape photo fills the circle top to bottom")
        #expect(framing.canMove(.left) && framing.canMove(.right))
        let left = framing.moved(.left)
        #expect(isClose(left.offset.width, -AvatarFraming.moveStep))
        #expect(left.cropRect.minX > framing.cropRect.minX, "the photo goes left, so more of its right shows")
        var edge = framing
        while edge.canMove(.left) { edge = edge.moved(.left) }
        #expect(isClose(edge.cropRect.maxX, 1))
        #expect(framing.stepped(in: true).canMove(.up), "zoomed in, it can move every way")
    }

    @Test("A pinch and a drag in screen points become diameters of the circle")
    func adjustmentFromPoints() {
        let circle = CGRect(x: 16, y: 200, width: 360, height: 360)

        let adjustment = AvatarFraming.Adjustment(
            magnification: 2, pinchStart: CGPoint(x: circle.midX + 90, y: circle.midY),
            translation: CGSize(width: 36, height: -18), circle: circle
        )

        #expect(adjustment.magnification == 2)
        #expect(isClose(adjustment.anchor.x, 0.25) && adjustment.anchor.y == 0)
        #expect(isClose(adjustment.translation.width, 0.1) && isClose(adjustment.translation.height, -0.05))
        let dragOnly = AvatarFraming.Adjustment(magnification: nil, pinchStart: nil, translation: .zero, circle: circle)
        #expect(dragOnly == AvatarFraming.Adjustment())
    }

    @Test("The circle fills the safe area's shorter side within its margins, in its centre")
    func circleLayout() {
        let circle = AvatarFraming.circle(
            in: CGSize(width: 393, height: 852), safeArea: EdgeInsets(top: 100, leading: 0, bottom: 34, trailing: 0),
            margin: 16
        )

        #expect(circle.width == 361 && circle.height == 361)
        #expect(circle.minX == 16)
        #expect(circle.minY == 278.5, "100 of bar, then (718 - 361) / 2 above the circle")
    }

    @Test("The framed square maps to whole pixels inside the image, square")
    func pixelMapping() {
        let landscape = AvatarFraming.pixelRect(
            for: CGRect(x: 0.125, y: 0, width: 0.75, height: 1), in: CGSize(width: 4000, height: 3000)
        )
        #expect(landscape == CGRect(x: 500, y: 0, width: 3000, height: 3000))
        let pastTheEdge = AvatarFraming.pixelRect(
            for: CGRect(x: 0.9, y: 0.9, width: 0.2, height: 0.2), in: CGSize(width: 100, height: 100)
        )
        #expect(pastTheEdge == CGRect(x: 80, y: 80, width: 20, height: 20), "a square past the edge is pulled inside")
        let rounded = AvatarFraming.pixelRect(
            for: CGRect(x: 0.333, y: 0.25, width: 0.3334, height: 0.5), in: CGSize(width: 301, height: 200)
        )
        #expect(rounded == CGRect(x: 100, y: 50, width: 100, height: 100))
    }

    @Test("Two crops a thousandth apart frame the same square; a zoom or a move does not")
    func sameCrop() {
        let square = AvatarFraming(pixelSize: CGSize(width: 1024, height: 1024))
        let nudged = CGRect(x: 0.0004, y: 0, width: 0.9996, height: 1)

        #expect(AvatarFraming.isSameCrop(square.cropRect, nudged))
        #expect(!AvatarFraming.isSameCrop(square.cropRect, square.zoomed(to: 1.5).cropRect))
        #expect(!AvatarFraming.isSameCrop(makeFraming().cropRect, makeFraming().moved(.left).cropRect))
    }

    @Test("A saved crop opens where she left it: zoom and position come back, so the crop is the same")
    func restoresASavedCrop() {
        let saved = makeFraming().zoomed(to: 2.2, around: CGPoint(x: 0.3, y: -0.2))
            .moved(by: CGSize(width: 0, height: 9))

        let reopened = AvatarFraming(pixelSize: CGSize(width: 4000, height: 3000), crop: saved.cropRect)

        #expect(isClose(reopened.zoom, saved.zoom))
        #expect(isClose(reopened.offset.width, saved.offset.width))
        #expect(isClose(reopened.offset.height, saved.offset.height))
        #expect(AvatarFraming.isSameCrop(reopened.cropRect, saved.cropRect))
        #expect(reopened.zoomed(to: 1).zoom == 1, "she can zoom out past the square, to the whole photo")
        #expect(AvatarFraming(pixelSize: CGSize(width: 4000, height: 3000), crop: nil) == makeFraming())
    }

    @Test("A framing chosen on a new photo opens the same on the original kept at 2048 px")
    func sameFramingOnTheKeptOriginal() {
        let chosen = makeFraming().zoomed(by: 100, around: CGPoint(x: -0.4, y: 0.3))
            .moved(by: CGSize(width: -1, height: 1))

        let kept = AvatarFraming(pixelSize: CGSize(width: 2048, height: 1536), crop: chosen.cropRect)

        #expect(AvatarFraming.isSameCrop(kept.cropRect, chosen.cropRect))
        #expect(kept.cropRect.width * 2048 >= AvatarFraming.smallestSavedSide - 1, "still 512 px of the kept photo")
    }
}
