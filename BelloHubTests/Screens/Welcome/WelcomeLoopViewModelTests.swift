//
//  WelcomeLoopViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The welcome loop's pause button and the conditions that stop it (WCAG 2.2.2, D194).
@MainActor
@Suite("WelcomeLoopViewModel")
struct WelcomeLoopViewModelTests {
    private let start = Date(timeIntervalSince1970: 1_000)

    @Test("On screen it plays; her pause holds it where it is, and play goes on from there")
    func pauseAndPlay() {
        let viewModel = WelcomeLoopViewModel()
        viewModel.update(isVisible: true, isActive: true, isHeld: false, at: start)
        #expect(viewModel.isPlaying)
        viewModel.togglePause(at: start.addingTimeInterval(2))
        #expect(!viewModel.isPlaying && viewModel.isPausedByUser)
        let held = viewModel.time(at: start.addingTimeInterval(30))
        #expect(abs(held - 1.4) < 0.0001)
        viewModel.togglePause(at: start.addingTimeInterval(30))
        #expect(viewModel.isPlaying)
        #expect(abs(viewModel.time(at: start.addingTimeInterval(31)) - 2.1) < 0.0001)
    }

    @Test("Leaving the screen or the app stops it; her pause survives coming back")
    func stopsAway() {
        let viewModel = WelcomeLoopViewModel()
        viewModel.update(isVisible: true, isActive: true, isHeld: false, at: start)
        viewModel.update(isVisible: true, isActive: false, isHeld: false, at: start.addingTimeInterval(1))
        #expect(!viewModel.isPlaying)
        viewModel.update(isVisible: false, isActive: true, isHeld: false, at: start.addingTimeInterval(2))
        #expect(!viewModel.isPlaying)
        viewModel.togglePause(at: start.addingTimeInterval(3))
        viewModel.update(isVisible: true, isActive: true, isHeld: false, at: start.addingTimeInterval(4))
        #expect(!viewModel.isPlaying, "she paused it")
    }

    @Test("A held loop (a picture, a UI test) never plays")
    func held() {
        let viewModel = WelcomeLoopViewModel()
        viewModel.update(isVisible: true, isActive: true, isHeld: true, at: start)
        #expect(!viewModel.isPlaying)
        #expect(viewModel.time(at: start.addingTimeInterval(10)) == 0)
    }
}
