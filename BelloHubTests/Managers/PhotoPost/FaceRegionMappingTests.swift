//
//  FaceRegionMappingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Testing

@Suite("FaceRegionMapping")
struct FaceRegionMappingTests {
    private let size = CGSize(width: 300, height: 400)

    @Test("Vision's bottom-left pixels become photo units from the top left")
    func upright() {
        let region = FaceRegionMapping.region(
            box: CGRect(x: 0.25, y: 0.25, width: 0.5, height: 0.5),
            leftEye: [CGPoint(x: 115, y: 250), CGPoint(x: 125, y: 250)],
            rightEye: [CGPoint(x: 175, y: 250), CGPoint(x: 185, y: 250)], imageSize: size
        )
        #expect(abs(region.eyes.center.x - 0.5) < 0.001)
        #expect(abs(region.eyes.center.y - 0.5) < 0.001)
        #expect(region.eyes.angle == 0)
        // Eyes 60 px apart: the band reaches well past the outer corners.
        #expect(region.eyes.size.width > 120 / 300)
        #expect(region.face.size.width > 0.5 && region.face.center.y < 400 / 300 / 2)
    }

    @Test("A turned head turns the band and the oval")
    func turned() {
        let region = FaceRegionMapping.region(
            box: CGRect(x: 0.25, y: 0.25, width: 0.5, height: 0.5), leftEye: [CGPoint(x: 120, y: 280)],
            rightEye: [CGPoint(x: 180, y: 220)], imageSize: size
        )
        // Lower at the right of the picture: clockwise.
        #expect(abs(region.eyes.angle - .pi / 4) < 0.001)
        #expect(region.face.angle == region.eyes.angle)
    }

    @Test("The order of the eyes does not matter")
    func swappedEyes() {
        let box = CGRect(x: 0.25, y: 0.25, width: 0.5, height: 0.5)
        let one = [CGPoint(x: 120, y: 250)], two = [CGPoint(x: 180, y: 240)]
        #expect(FaceRegionMapping.region(box: box, leftEye: one, rightEye: two, imageSize: size)
            == FaceRegionMapping.region(box: box, leftEye: two, rightEye: one, imageSize: size))
    }

    @Test("Without both eyes the band still covers the part of the face where eyes are")
    func noEyes() {
        let region = FaceRegionMapping.region(
            box: CGRect(x: 0.25, y: 0.25, width: 0.5, height: 0.5), leftEye: [], rightEye: [], imageSize: size
        )
        #expect(region.eyes.size.width >= 0.5 && region.eyes.center.y < region.face.center.y + 0.1)
    }
}
