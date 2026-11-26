//
//  ToastTimingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("ToastTiming")
struct ToastTimingTests {
    private let short = "Archived"
    private let long = String(repeating: "a", count: ToastTiming.longMessageLength + 1)

    @Test("done, sent and waiting without a button stay 3 s")
    func plainToasts() {
        for kind in [ToastKind.done, .sent, .waiting] {
            #expect(ToastTiming.lifetime(kind: kind, hasAction: false, message: short) == .seconds(3))
        }
    }

    @Test("A problem without a button stays 4.5 s")
    func problem() {
        #expect(ToastTiming.lifetime(kind: .problem, hasAction: false, message: short) == .seconds(4.5))
    }

    @Test("Any toast with a button stays 6 s")
    func withAButton() {
        for kind in [ToastKind.done, .sent, .waiting, .problem] {
            #expect(ToastTiming.lifetime(kind: kind, hasAction: true, message: short) == .seconds(6))
        }
    }

    @Test("A message longer than 60 characters gets 1.5 s more")
    func longMessage() {
        #expect(ToastTiming.lifetime(kind: .done, hasAction: false, message: long) == .seconds(4.5))
        #expect(ToastTiming.lifetime(kind: .problem, hasAction: true, message: long) == .seconds(7.5))
    }

    @Test("With VoiceOver a toast with a button stays at least 12 s; without a button nothing changes")
    func voiceOver() {
        let context = ToastTiming.Context(voiceOverRunning: true)
        #expect(ToastTiming.lifetime(kind: .done, hasAction: true, message: short, context: context) == .seconds(12))
        #expect(ToastTiming.lifetime(kind: .done, hasAction: false, message: short, context: context) == .seconds(3))
    }

    @Test("With Switch Control a toast with a button stays until dismissed; without one nothing changes")
    func switchControl() {
        let context = ToastTiming.Context(switchControlRunning: true)
        #expect(ToastTiming.lifetime(kind: .done, hasAction: true, message: short, context: context) == .untilDismissed)
        let problem = ToastTiming.lifetime(kind: .problem, hasAction: false, message: short, context: context)
        #expect(problem == .seconds(4.5))
    }

    @Test("Working stays until its result, at most 60 s")
    func working() {
        #expect(ToastTiming.lifetime(kind: .working, hasAction: false, message: short) == .seconds(60))
    }

    @Test("-uiToastHold keeps every toast 60 s, whatever the assistive state")
    func hold() {
        let context = ToastTiming.Context(switchControlRunning: true, holdsForUITests: true)
        #expect(ToastTiming.lifetime(kind: .done, hasAction: true, message: short, context: context) == .seconds(60))
        #expect(ToastTiming.lifetime(kind: .sent, hasAction: false, message: short, context: context) == .seconds(60))
    }
}
