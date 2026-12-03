//
//  AmbientClock.swift
//  BelloHub
//

import Foundation

/// How long a decoration that moves by itself (the hero's drift and mist) has been moving. Each time its screen shows
/// it gets a full `Motion.ambientLimit` again, as in the prototype, and it always goes on from the place where it
/// stopped: no pause, no limit and no return to the screen ever makes it jump. Pure, so it is tested without a view.
struct AmbientClock: Equatable {
    /// Names one run, so a run that ended late cannot stop the next one.
    struct Run: Equatable {
        fileprivate let number: Int
    }

    private var moved: TimeInterval = 0
    private var startedAt: Date?
    private var runs = 0

    /// Starts moving at `date`, with the whole time ahead.
    mutating func start(at date: Date) -> Run {
        settle(at: date)
        runs += 1
        startedAt = date
        return Run(number: runs)
    }

    /// Stops `run` in place; nothing happens when another run started since.
    mutating func stop(_ run: Run, at date: Date) {
        guard run.number == runs else { return }
        settle(at: date)
    }

    var isRunning: Bool { startedAt != nil }

    /// Seconds of movement up to `date`, over every run.
    func elapsed(at date: Date) -> TimeInterval {
        guard let startedAt else { return moved }
        return moved + min(max(date.timeIntervalSince(startedAt), 0), Motion.ambientLimit)
    }

    private mutating func settle(at date: Date) {
        moved = elapsed(at: date)
        startedAt = nil
    }
}
