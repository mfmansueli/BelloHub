//
//  AccessibilityMotionTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// Prefer Cross-Fade, Dim Flashing Lights and the unread dot's budget (accessibility-excellence.md section 2.3).
@Suite("Motion accessibility settings")
struct AccessibilityMotionTests {
    private let crossFade = MotionPolicy(prefersCrossFade: true)
    private let dim = MotionPolicy(dimFlashingLights: true)

    // MARK: - Prefer Cross-Fade

    @Test("Prefer Cross-Fade stops every travel but keeps fades, presses and loops")
    func crossFadePolicy() {
        #expect(!crossFade.allowsTravel)
        #expect(crossFade.allowsMovement)
        #expect(crossFade.allowsFade)
        #expect(crossFade.allowsAmbient)
    }

    @Test("Travel needs movement and no cross-fade preference",
          arguments: [(false, false, false, true), (true, false, false, false), (false, true, false, false),
                      (false, false, true, false)])
    func travelMatrix(reduce: Bool, crossFade: Bool, testing: Bool, expected: Bool) {
        let policy = MotionPolicy(reduceMotion: reduce, uiTesting: testing, prefersCrossFade: crossFade)

        #expect(policy.allowsTravel == expected)
    }

    @Test("With Prefer Cross-Fade a block arrives in place with a fade, and a new day does not slide")
    func crossFadeArrivalAndDay() {
        #expect(MotionArrival.frame(shown: false, policy: crossFade) == .init(opacity: 0, offsetY: 0))
        #expect(MotionArrival.animation(index: 3, policy: crossFade) != nil)
        for travel in [DaySlide.Travel.forward, .backward] {
            #expect(DaySlide.startOffset(travel, layoutDirection: .leftToRight, policy: crossFade) == 0)
            #expect(DaySlide.startOffset(travel, layoutDirection: .rightToLeft, policy: crossFade) == 0)
        }
    }

    @Test("With Prefer Cross-Fade digits crossfade, rows fade and a moved block is simply there")
    func crossFadeChanges() {
        #expect(MotionChange.numberStyle(policy: crossFade) == .crossfade)
        #expect(MotionChange.rowStyle(policy: crossFade) == .fade)
        #expect(MotionChange.animation(.settle, policy: crossFade) == nil)
        #expect(MotionChange.animation(.slide, policy: crossFade) != nil)
    }

    @Test("The success pop is not travel, so Prefer Cross-Fade keeps it")
    func crossFadeKeepsThePop() {
        // `SuccessSeal` pops when the policy allows movement.
        #expect(crossFade.allowsMovement)
    }

    // MARK: - Dim Flashing Lights and the dark interface

    @Test("Dim Flashing Lights removes the capture flash and nothing else")
    func dimRemovesTheFlash() {
        #expect(CaptureFlash.peakOpacity(policy: dim) == 0)
        #expect(CaptureFlash.peakOpacity(policy: dim, isDark: true) == 0)
        #expect(dim.allowsMovement)
        #expect(dim.allowsTravel)
    }

    @Test("In dark appearance the flash is half as bright, never the full white")
    func darkFlashIsHalf() {
        #expect(CaptureFlash.peakOpacity(policy: MotionPolicy(), isDark: true) == Motion.flashOpacity / 2)
        #expect(CaptureFlash.peakOpacity(policy: MotionPolicy(), isDark: false) == Motion.flashOpacity)
    }

    @Test("No flash with Reduce Motion, Dim Flashing Lights or in UI tests",
          arguments: [MotionPolicy(reduceMotion: true), MotionPolicy(uiTesting: true),
                      MotionPolicy(dimFlashingLights: true)])
    func flashOffWhenRestricted(policy: MotionPolicy) {
        #expect(!policy.allowsFlash)
        #expect(CaptureFlash.peakOpacity(policy: policy) == 0)
    }

    // MARK: - Unread dot pulse budget

    @Test("The unread dot pulses at most twice and stops within the 5 s WCAG 2.2.2 allows")
    func pulseBudget() {
        let policy = MotionPolicy()

        #expect(UnreadPulse.pulses(policy: policy) == 2)
        #expect(UnreadPulse.totalDuration(policy: policy) <= Motion.ambientInformationBudget)
        #expect(UnreadPulse.isPulsing(elapsed: 0, policy: policy))
        #expect(UnreadPulse.isPulsing(elapsed: 4.9, policy: policy))
        #expect(!UnreadPulse.isPulsing(elapsed: 5, policy: policy))
        #expect(!UnreadPulse.isPulsing(elapsed: 60, policy: policy))
        #expect(!UnreadPulse.isPulsing(elapsed: -1, policy: policy))
    }

    @Test("The dot rests with Reduce Motion, Low Power Mode and in UI tests",
          arguments: [MotionPolicy(reduceMotion: true), MotionPolicy(lowPowerMode: true),
                      MotionPolicy(uiTesting: true)])
    func pulseOffWhenRestricted(policy: MotionPolicy) {
        #expect(UnreadPulse.pulses(policy: policy) == 0)
        #expect(!UnreadPulse.isPulsing(elapsed: 0, policy: policy))
    }

    @Test("A toast fades in instead of dropping with Prefer Cross-Fade")
    func toastFadesWithCrossFade() {
        #expect(ToastMotion.entrance(policy: crossFade) == .fade(duration: Motion.Duration.reducedFade))
        #expect(ToastMotion.glyphArrival(policy: crossFade) == .animated)
    }

    // MARK: - Environment

    @Test("An override turns a setting on; without one the environment reads the system, which is off in tests")
    func overridesTurnSettingsOn() {
        var environment = EnvironmentValues()
        #expect(!environment.differentiatesWithoutColor)
        #expect(!environment.showsButtonShapes)
        #expect(!environment.dimsFlashingLights)
        #expect(environment.typographyLegibilityWeight != .bold)

        environment.accessibilityOverrides = AccessibilityOverrides(
            boldText: true, differentiateWithoutColor: true, buttonShapes: true, crossFade: true,
            dimFlashingLights: true
        )

        #expect(environment.typographyLegibilityWeight == .bold)
        #expect(environment.differentiatesWithoutColor)
        #expect(environment.showsButtonShapes)
        #expect(environment.prefersCrossFade)
        #expect(environment.dimsFlashingLights)
        #expect(environment.motionPolicy.prefersCrossFade)
        #expect(environment.motionPolicy.dimFlashingLights)
    }

    @Test("The launch hooks parse into their options")
    func launchHooksParse() {
        let options = LaunchOptions(arguments: [
            "-uiBoldText", "-uiButtonShapes", "-uiCrossFade", "-uiDimFlashing", "-uiDifferentiateWithoutColor"
        ])

        #expect(options.uiBoldText)
        #expect(options.uiButtonShapes)
        #expect(options.uiCrossFade)
        #expect(options.uiDimFlashing)
        #expect(options.uiDifferentiateWithoutColor)
        #expect(!LaunchOptions(arguments: []).uiBoldText)
    }
}
