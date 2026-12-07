//
//  WelcomeLoopClock.swift
//  BelloHub
//

import Foundation

/// The welcome loop's one clock: where in the 15 s loop it is, playing at the owner's speed or held. Pausing (her
/// button, the app going to the background, the screen leaving) keeps the place, and playing again goes on from it,
/// so nothing ever jumps. Pure, so it is tested without a view.
struct WelcomeLoopClock: Equatable {
    var speed = WelcomeLoopSchedule.speed
    /// The loop's time when it last stopped (or when it started now).
    private var position = 0.0
    private var startedAt: Date?

    init(speed: Double = WelcomeLoopSchedule.speed, position: Double = 0) {
        self.speed = speed
        self.position = position
    }

    var isRunning: Bool { startedAt != nil }

    /// Starts playing at `date` from where it is; nothing happens when it already plays.
    mutating func play(at date: Date) {
        guard startedAt == nil else { return }
        startedAt = date
    }

    /// Holds at `date`, keeping the place.
    mutating func pause(at date: Date) {
        position = time(at: date)
        startedAt = nil
    }

    /// The loop's time at `date`, in seconds of the loop (0 up to 15).
    func time(at date: Date) -> Double {
        guard let startedAt else { return position }
        return WelcomeLoopSchedule.loopTime(
            elapsed: max(date.timeIntervalSince(startedAt), 0), from: position, speed: speed
        )
    }
}
