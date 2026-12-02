//
//  PostPhotoPlacementTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Testing

@Suite("PostPhotoPlacement")
struct PostPhotoPlacementTests {
    @Test("A photo fills its box from the middle, whichever way it is longer", arguments: [
        CGSize(width: 300, height: 400), CGSize(width: 400, height: 300)
    ])
    func fills(photo: CGSize) {
        let box = CGRect(x: 64, y: 296, width: 463, height: 934)
        let drawn = PostPhotoPlacement(photo: photo, filling: box).drawn
        #expect(drawn.insetBy(dx: -0.01, dy: -0.01).contains(box))
        #expect(abs(drawn.midX - box.midX) < 0.01 && abs(drawn.midY - box.midY) < 0.01)
        #expect(abs(drawn.width / drawn.height - photo.width / photo.height) < 0.001)
    }

    @Test("A point goes to the photo and back to the same place")
    func roundTrip() {
        let box = CGRect(x: 64, y: 296, width: 463, height: 934)
        let placement = PostPhotoPlacement(photo: CGSize(width: 300, height: 400), filling: box)
        let point = CGPoint(x: 200, y: 700)
        let back = placement.postPoint(placement.photoPoint(point))
        #expect(abs(back.x - point.x) < 0.001 && abs(back.y - point.y) < 0.001)
        #expect(abs(placement.photoPoint(CGPoint(x: placement.drawn.maxX, y: 0)).x - 1) < 0.001)
    }
}
