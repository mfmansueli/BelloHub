//
//  WelcomeLoopScheduleTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The welcome loop's beats, captions, stills and clock (D194): six beats over 15 s at 0.7x, a caption a beat that
/// comes in just before it, a still per beat with Reduce Motion, and a clock that pauses where it is.
@Suite("WelcomeLoopSchedule")
struct WelcomeLoopScheduleTests {
    @Test("One round takes 15 s of the loop, about 21.4 s on screen at 0.7x")
    func roundLength() {
        #expect(WelcomeLoopSchedule.length == 15)
        #expect(abs(WelcomeLoopSchedule.realLength - 15 / 0.7) < 0.0001)
        let stills = WelcomeLoopBeat.allCases.map { WelcomeLoopSchedule.stillDuration(of: $0) }.reduce(0, +)
        #expect(abs(stills - WelcomeLoopSchedule.realLength) < 0.0001, "the stills take one round too")
    }

    @Test("The beat follows the boundaries and wraps around the loop")
    func beats() {
        #expect(WelcomeLoopSchedule.beat(at: 0) == .booking)
        #expect(WelcomeLoopSchedule.beat(at: 2.49) == .booking)
        #expect(WelcomeLoopSchedule.beat(at: 2.5) == .form)
        #expect(WelcomeLoopSchedule.beat(at: 7.5) == .photos)
        #expect(WelcomeLoopSchedule.beat(at: 10.5) == .followUp)
        #expect(WelcomeLoopSchedule.beat(at: 14.99) == .record)
        #expect(WelcomeLoopSchedule.beat(at: 15.1) == .booking)
        #expect(WelcomeLoopSchedule.beat(at: -0.5) == .record)
    }

    @Test("Each beat's still is a moment inside the beat", arguments: WelcomeLoopBeat.allCases)
    func stillsInsideTheirBeat(beat: WelcomeLoopBeat) {
        #expect(beat.start < beat.keyMoment && beat.keyMoment < beat.end)
        #expect(WelcomeLoopSchedule.stillBeat(at: beat.keyMoment) == beat)
    }

    @Test("A caption arrives just before its beat; the first comes back over the loop's end")
    func captions() {
        #expect(WelcomeLoopSchedule.captionBeat(at: 0) == .booking)
        #expect(WelcomeLoopSchedule.captionBeat(at: 2.44) == .booking)
        #expect(WelcomeLoopSchedule.captionBeat(at: 2.46) == .form)
        #expect(WelcomeLoopSchedule.captionBeat(at: 14.0) == .record)
        #expect(WelcomeLoopSchedule.captionBeat(at: 14.5) == .booking)
    }

    @Test("At each beat's main moment only its caption shows, its words in place", arguments: WelcomeLoopBeat.allCases)
    func captionAtKeyMoment(beat: WelcomeLoopBeat) {
        for other in WelcomeLoopBeat.allCases {
            let caption = WelcomeLoopCaptionMotion.caption(other).frame(at: beat.keyMoment)
            #expect(caption.opacity == (other == beat ? 1 : 0), "\(other) at \(beat)'s moment")
        }
        for index in 0..<6 {
            let word = WelcomeLoopCaptionMotion.word(index, of: beat).frame(at: beat.keyMoment)
            #expect(word.opacity == 1 && abs(word.dy) < 0.01, "word \(index) of \(beat)")
        }
        #expect(WelcomeLoopCaptionMotion.tile(beat).frame(at: beat.keyMoment).opacity == 1)
    }

    @Test("The caption tracks end where they start", arguments: WelcomeLoopBeat.allCases)
    func captionTracksAreSeamless(beat: WelcomeLoopBeat) {
        #expect(WelcomeLoopCaptionMotion.caption(beat).isSeamless)
        #expect(WelcomeLoopCaptionMotion.tile(beat).isSeamless)
        for index in 0..<12 {
            #expect(WelcomeLoopCaptionMotion.word(index, of: beat).isSeamless, "word \(index)")
        }
    }

    @Test("Still, only the still's caption shows")
    func stillCaption() {
        #expect(WelcomeLoopCaptionMotion.stillOpacity(of: .photos, at: 8) == 1)
        #expect(WelcomeLoopCaptionMotion.stillOpacity(of: .form, at: 8) == 0)
    }

    // MARK: - Clock

    @Test("The clock plays at 0.7x, pauses where it is and goes on from there")
    func clock() {
        let start = Date(timeIntervalSince1970: 1_000)
        var clock = WelcomeLoopClock()
        #expect(clock.time(at: start) == 0 && !clock.isRunning)
        clock.play(at: start)
        #expect(abs(clock.time(at: start.addingTimeInterval(10)) - 7) < 0.0001)
        clock.play(at: start.addingTimeInterval(5))
        #expect(abs(clock.time(at: start.addingTimeInterval(10)) - 7) < 0.0001, "playing again changes nothing")
        clock.pause(at: start.addingTimeInterval(10))
        #expect(abs(clock.time(at: start.addingTimeInterval(60)) - 7) < 0.0001, "paused, it holds")
        clock.play(at: start.addingTimeInterval(60))
        #expect(abs(clock.time(at: start.addingTimeInterval(70)) - 14) < 0.0001)
        #expect(abs(clock.time(at: start.addingTimeInterval(72)) - 0.4) < 0.0001, "past 15 s it starts over")
    }

    // MARK: - Mode

    @Test("Reduce Motion and Low Power Mode show stills; otherwise it moves")
    func mode() {
        #expect(WelcomeLoopMode.mode(reduceMotion: false, lowPowerMode: false) == .moving)
        #expect(WelcomeLoopMode.mode(reduceMotion: true, lowPowerMode: false) == .stills)
        #expect(WelcomeLoopMode.mode(reduceMotion: false, lowPowerMode: true) == .stills)
    }

    @Test("It plays only on screen, with the app active, not held and not paused by her")
    func plays() {
        #expect(WelcomeLoopMode.plays(isPausedByUser: false, isVisible: true, isActive: true, isHeld: false))
        #expect(!WelcomeLoopMode.plays(isPausedByUser: true, isVisible: true, isActive: true, isHeld: false))
        #expect(!WelcomeLoopMode.plays(isPausedByUser: false, isVisible: false, isActive: true, isHeld: false))
        #expect(!WelcomeLoopMode.plays(isPausedByUser: false, isVisible: true, isActive: false, isHeld: false))
        #expect(!WelcomeLoopMode.plays(isPausedByUser: false, isVisible: true, isActive: true, isHeld: true))
    }
}
