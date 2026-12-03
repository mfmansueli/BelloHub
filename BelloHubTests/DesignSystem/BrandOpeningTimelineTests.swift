//
//  BrandOpeningTimelineTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// The animated icon is a pure function of time (D165): where it begins, where it ends, and that it never jumps.
@MainActor
@Suite("BrandOpeningTimeline")
struct BrandOpeningTimelineTests {
    private func at(_ time: TimeInterval) -> BrandOpeningTimeline { BrandOpeningTimeline(time: time) }

    @Test("It begins with nothing on the page")
    func beginning() {
        let moment = at(0)
        #expect(moment.born == 0 && moment.run == 0 && moment.reliefTime == 0 && moment.orange == 0)
        #expect(moment.lift == 0 && moment.word(0).progress == 0 && moment.word(1).progress == 0)
    }

    @Test("It ends as the still icon with its name")
    func ending() {
        for time in [BrandOpeningTimeline.duration, 30] {
            let moment = at(time)
            #expect(moment.isLetterWhole && moment.reliefTime == 1 && moment.orange == 1 && moment.lift == 1)
            #expect(abs(moment.breath - 1) < 0.000_1)
            for index in 0...1 {
                let word = moment.word(index)
                #expect(word.progress == 1 && word.letters == 1 && word.scale == 1 && word.height == 1)
                #expect(word.drop == 0 && word.block == 0)
            }
        }
    }

    @Test("One thing after another: the drop, the green and the orange, Bello, Hub")
    func order() {
        #expect(at(0.4).reliefTime == 0, "the green came out before the letter was nearly whole")
        #expect(at(0.5).isLetterWhole)
        #expect(at(0.9).orange == 1)
        #expect(at(0.95).word(0).progress > 0 && at(0.95).word(1).progress == 0)
    }

    @Test("Nothing jumps from one frame to the next")
    func continuity() {
        let frame = 1.0 / 120
        for step in 0..<Int(BrandOpeningTimeline.duration / frame) {
            let now = at(Double(step) * frame), next = at(Double(step + 1) * frame)
            #expect(abs(next.run - now.run) < 0.06)
            #expect(abs(next.lift - now.lift) < 0.16)
            #expect(abs(next.breath - now.breath) < 0.01)
            #expect(abs(next.orange - now.orange) < 0.08)
            #expect(abs(next.word(0).scale - now.word(0).scale) < 0.08)
        }
    }

    @Test("The moment a point of the line is passed is the inverse of the run")
    func inverse() {
        for value in stride(from: CGFloat(0), through: 1, by: 0.1) {
            let back = BrandOpeningTimeline.smooth(BrandOpeningTimeline.smoothInverse(value))
            #expect(abs(back - value) < 0.000_1)
        }
    }

    @Test("The line starts at the tip of the b, goes forward only and stays inside the icon")
    func line() throws {
        let points = BrandDropLine.points
        let first = try #require(points.first), last = try #require(points.last)
        #expect(first.share == 0 && last.share == 1)
        #expect(zip(points, points.dropFirst()).allSatisfy { $0.share < $1.share })
        let icon = CGRect(x: 0, y: 0, width: 1024, height: 1024)
        #expect(points.allSatisfy { icon.contains($0.center) })
        #expect(BrandDropLine.head(at: 0).center == first.center)
        #expect(BrandDropLine.head(at: 1).center == last.center)
    }

    @Test("Both words are in the app, at the size the drawing uses", arguments: BrandNameWord.allCases)
    func words(word: BrandNameWord) throws {
        let image = try #require(UIImage(named: word.rawValue))
        #expect(abs(image.size.width / image.size.height - word.width / BrandNameWord.height) < 0.02)
    }
}
