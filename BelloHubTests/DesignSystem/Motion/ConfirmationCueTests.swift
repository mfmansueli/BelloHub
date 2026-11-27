//
//  ConfirmationCueTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("ConfirmationCue and CaptureFlash")
struct ConfirmationCueTests {
    @Test("The inline check draws in half a second, and at once with Reduce Motion")
    func inlineCheck() {
        #expect(ConfirmationCue.inlineDrawDuration(policy: MotionPolicy()) == 0.5)
        #expect(ConfirmationCue.inlineDrawDuration(policy: MotionPolicy(reduceMotion: true)) == 0)
        #expect(ConfirmationCue.inlineDrawDuration(policy: MotionPolicy(uiTesting: true)) == 0)
    }

    @Test("The result steps' seal pops normally and appears finished with Reduce Motion, in UI tests too")
    func sealMotion() {
        // `SuccessSeal` plays its pop only when the policy allows movement.
        #expect(MotionPolicy().allowsMovement)
        #expect(!MotionPolicy(reduceMotion: true).allowsMovement)
        #expect(!MotionPolicy(uiTesting: true).allowsMovement)
    }

    @Test("The capture flash is 20 percent white for 0.12 s, and none with Reduce Motion or in UI tests")
    func captureFlash() {
        #expect(CaptureFlash.peakOpacity(policy: MotionPolicy()) == 0.2)
        #expect(CaptureFlash.duration(policy: MotionPolicy()) == 0.12)
        #expect(CaptureFlash.peakOpacity(policy: MotionPolicy(reduceMotion: true)) == 0)
        #expect(CaptureFlash.peakOpacity(policy: MotionPolicy(uiTesting: true)) == 0)
    }
}
