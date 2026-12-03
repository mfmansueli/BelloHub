//
//  RowPressStyleTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@MainActor
@Suite("RowPressStyle")
struct RowPressStyleTests {
    @Test("A press is always seen: a small dim with the shrink, a stronger one when nothing may move")
    func dim() {
        #expect(RowPressStyle.pressedOpacity(policy: MotionPolicy()) == Motion.pressOpacity)
        #expect(RowPressStyle.pressedOpacity(policy: MotionPolicy(reduceMotion: true)) == Motion.pressOpacityStill)
        #expect(Motion.pressOpacityStill < Motion.pressOpacity)
    }
}
