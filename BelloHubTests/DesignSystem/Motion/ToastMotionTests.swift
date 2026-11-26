//
//  ToastMotionTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ToastMotion")
struct ToastMotionTests {
    @Test("By default the pill drops 8 pt as it fades in and its icon makes its gesture")
    func defaultMotion() {
        let policy = MotionPolicy()
        #expect(ToastMotion.entrance(policy: policy) == .drop(offset: 8, duration: 0.28))
        #expect(ToastMotion.glyphArrival(policy: policy) == .animated)
        #expect(ToastMotion.hapticDelay(policy: policy) == ToastMotion.glyphLands)
        #expect(ToastMotion.exit(policy: policy) == 0.2)
    }

    @Test("Reduce Motion: a 0.2 s fade, the icon arrives still and finished, the haptic at once")
    func reduceMotion() {
        let policy = MotionPolicy(reduceMotion: true)
        #expect(ToastMotion.entrance(policy: policy) == .fade(duration: 0.2))
        #expect(ToastMotion.glyphArrival(policy: policy) == .settled)
        #expect(ToastMotion.hapticDelay(policy: policy) == 0)
    }

    @Test("UI tests: the pill appears and goes at once")
    func uiTesting() {
        let policy = MotionPolicy(uiTesting: true)
        #expect(ToastMotion.entrance(policy: policy) == ToastMotion.Entrance.none)
        #expect(ToastMotion.exit(policy: policy) == 0)
        #expect(ToastMotion.glyphArrival(policy: policy) == .settled)
    }

    @Test("Low Power Mode changes nothing: the motion is one-shot, not ambient")
    func lowPowerMode() {
        let policy = MotionPolicy(lowPowerMode: true)
        #expect(ToastMotion.entrance(policy: policy) == ToastMotion.entrance(policy: MotionPolicy()))
        #expect(ToastMotion.glyphArrival(policy: policy) == .animated)
    }

    @Test("Everything is over by about 0.65 s, and the pill leaves faster than it arrives")
    func budget() {
        #expect(ToastMotion.settlesBy <= 0.65)
        #expect(ToastMotion.exitDuration < ToastMotion.entranceDuration)
        #expect(ToastMotion.shakeAngles.last == 0)
    }
}
