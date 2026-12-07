//
//  WelcomeLoopViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// The welcome loop's clock and whether it plays (D194): the stage and the caption read the same clock, so they move
/// together. It plays only while the welcome is on screen, the app is active, nothing holds it (a picture, a UI test)
/// and she has not paused it (WCAG 2.2.2); paused, it keeps its place and goes on from there.
@MainActor @Observable final class WelcomeLoopViewModel {
    private(set) var clock: WelcomeLoopClock
    /// She paused it with the button.
    private(set) var isPausedByUser = false
    private var isVisible = false
    private var isActive = true
    private var isHeld = false

    init(clock: WelcomeLoopClock = WelcomeLoopClock()) {
        self.clock = clock
    }

    // MARK: - Reading

    /// The loop's moment at `date`.
    func time(at date: Date) -> Double {
        clock.time(at: date)
    }

    var isPlaying: Bool { clock.isRunning }

    // MARK: - Actions

    /// The pause and play button.
    func togglePause(at date: Date = .now) {
        isPausedByUser.toggle()
        apply(at: date)
    }

    /// The screen, the app or a picture changed what may play.
    func update(isVisible: Bool, isActive: Bool, isHeld: Bool, at date: Date = .now) {
        self.isVisible = isVisible
        self.isActive = isActive
        self.isHeld = isHeld
        apply(at: date)
    }

    // MARK: - Private

    private func apply(at date: Date) {
        let plays = WelcomeLoopMode.plays(
            isPausedByUser: isPausedByUser, isVisible: isVisible, isActive: isActive, isHeld: isHeld
        )
        if plays { clock.play(at: date) } else { clock.pause(at: date) }
    }
}
