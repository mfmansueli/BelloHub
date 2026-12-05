//
//  LaunchOpeningModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// When the animated icon covers the app (D165).
@MainActor
@Suite("LaunchOpeningModel")
struct LaunchOpeningModelTests {
    private let now = Date(timeIntervalSinceReferenceDate: 800_000_000)

    private func makeModel(plays: Bool = true, ready: Bool = true) -> LaunchOpeningModel {
        let model = LaunchOpeningModel(plays: plays)
        model.setReady(ready)
        return model
    }

    @Test("It waits for the app to be in front, plays once and leaves")
    func plays() {
        let model = makeModel()
        #expect(model.isShowing && model.time(at: now) == 0)
        model.begin(now: now)
        #expect(abs(model.time(at: now.addingTimeInterval(0.7)) - 0.7) < 0.000_1)
        model.end()
        #expect(!model.isShowing)
    }

    @Test("It never comes back in the same launch")
    func once() {
        let model = makeModel()
        model.begin(now: now)
        model.end()
        model.begin(now: now.addingTimeInterval(600))
        model.setReady(false)
        model.setReady(true)
        #expect(!model.isShowing)
    }

    @Test("Coming to the front again does not start it over")
    func clockStartsOnce() {
        let model = makeModel()
        model.begin(now: now)
        model.begin(now: now.addingTimeInterval(1))
        #expect(model.time(at: now.addingTimeInterval(1)) == 1)
    }

    @Test("The last frame stays until the first screen is ready")
    func holds() {
        let model = makeModel(ready: false)
        model.begin(now: now)
        model.end()
        #expect(model.phase == .holding)
        #expect(model.time(at: now) == BrandOpeningTimeline.duration)
        model.setReady(true)
        #expect(!model.isShowing)
    }

    @Test("A touch before it ends skips it")
    func skip() {
        let model = makeModel()
        model.begin(now: now)
        model.end()
        model.end()
        #expect(model.phase == .finished)
    }

    @Test("A launch that does not play it shows the app at once")
    func off() {
        let model = makeModel(plays: false, ready: false)
        #expect(!model.isShowing)
        model.begin(now: now)
        #expect(!model.isShowing)
    }

    @Test("UI tests skip it unless they ask for it")
    func rule() {
        #expect(LaunchOpeningRule.plays(isUITesting: false, isAsked: false))
        #expect(!LaunchOpeningRule.plays(isUITesting: true, isAsked: false))
        #expect(LaunchOpeningRule.plays(isUITesting: true, isAsked: true))
        #expect(LaunchOptions(arguments: ["-uiTesting", "-uiOpening"]).showsOpening)
        #expect(!LaunchOptions(arguments: ["-uiTesting"]).showsOpening)
    }
}
