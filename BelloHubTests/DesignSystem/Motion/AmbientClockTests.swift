//
//  AmbientClockTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("AmbientClock")
struct AmbientClockTests {
    private let start = Date(timeIntervalSinceReferenceDate: 800_000_000)

    @Test("It rests until it starts, then counts the seconds")
    func counts() {
        var clock = AmbientClock()
        #expect(!clock.isRunning)
        #expect(clock.elapsed(at: start) == 0)

        _ = clock.start(at: start)

        #expect(clock.isRunning)
        #expect(clock.elapsed(at: start.addingTimeInterval(12)) == 12)
    }

    @Test("A run never passes the ambient limit, however late it is read")
    func limit() {
        var clock = AmbientClock()
        _ = clock.start(at: start)

        #expect(clock.elapsed(at: start.addingTimeInterval(500)) == Motion.ambientLimit)
    }

    @Test("It stops where it is and goes on from there, so the glow never jumps")
    func keepsItsPlace() {
        var clock = AmbientClock()
        let run = clock.start(at: start)
        clock.stop(run, at: start.addingTimeInterval(20))
        #expect(!clock.isRunning)
        #expect(clock.elapsed(at: start.addingTimeInterval(90)) == 20)

        _ = clock.start(at: start.addingTimeInterval(100))

        #expect(clock.elapsed(at: start.addingTimeInterval(100)) == 20)
        #expect(clock.elapsed(at: start.addingTimeInterval(105)) == 25)
    }

    @Test("Each time the screen shows it has the whole time again")
    func wholeTimeAgain() {
        var clock = AmbientClock()
        let run = clock.start(at: start)
        clock.stop(run, at: start.addingTimeInterval(Motion.ambientLimit))

        _ = clock.start(at: start.addingTimeInterval(300))

        #expect(clock.elapsed(at: start.addingTimeInterval(1_000)) == 2 * Motion.ambientLimit)
    }

    @Test("A run that ends late does not stop the one that started after it")
    func lateEnd() {
        var clock = AmbientClock()
        let first = clock.start(at: start)
        let second = clock.start(at: start.addingTimeInterval(10))

        clock.stop(first, at: start.addingTimeInterval(11))
        #expect(clock.isRunning)
        #expect(clock.elapsed(at: start.addingTimeInterval(15)) == 15)

        clock.stop(second, at: start.addingTimeInterval(15))
        #expect(!clock.isRunning)
    }

    @Test("A clock set back never makes it run backwards")
    func clockSetBack() {
        var clock = AmbientClock()
        _ = clock.start(at: start)

        #expect(clock.elapsed(at: start.addingTimeInterval(-30)) == 0)
    }
}
