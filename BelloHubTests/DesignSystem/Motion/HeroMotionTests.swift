//
//  HeroMotionTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import SwiftUI
import Testing

@MainActor
@Suite("Hero motion")
struct HeroMotionTests {
    @Test("The glow goes 14 s each way between its two ends and starts in the middle")
    func drift() {
        #expect(HeroSurface.drift(elapsed: 0) == 0)
        #expect(abs(HeroSurface.drift(elapsed: 7) - 1) < 0.0001)
        #expect(abs(HeroSurface.drift(elapsed: 14)) < 0.0001)
        #expect(abs(HeroSurface.drift(elapsed: 21) + 1) < 0.0001)
    }

    @Test("The sheen starts and ends outside the card, its tilt included")
    func sheenEnds() {
        #expect(HeroSheen.leadingEdge(progress: 0) + HeroSheen.width < 0, "it enters unseen")
        #expect(HeroSheen.leadingEdge(progress: 1) >= 1, "it leaves unseen")
    }

    @Test("The tilted band is as tall as the card on every hero, so its ends never show",
          arguments: [CGFloat(1.5), 2, 2.6])
    func sheenCoversTheHeight(widthOverHeight: CGFloat) {
        let tilt = CGFloat(abs(HeroSheen.tilt.radians))
        let band = 1 + 2 * HeroSheen.overhang
        // Turned, the band loses the height its own width takes at the ends.
        let covered = band * cos(tilt) - HeroSheen.width * widthOverHeight * sin(tilt)
        #expect(covered >= 1)
    }
}
