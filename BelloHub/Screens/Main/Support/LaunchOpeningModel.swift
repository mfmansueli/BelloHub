//
//  LaunchOpeningModel.swift
//  BelloHub
//

import Foundation

/// When the animated icon covers the app (D165): once per cold launch, from the first moment the app is in front until
/// the animation ended and the first screen is ready. A touch ends it. It never comes back in the same launch, so
/// coming back from the background is instant.
@MainActor
@Observable
final class LaunchOpeningModel {
    enum Phase: Equatable {
        /// The app is not in front yet: the plain page, like the launch screen.
        case waiting
        case playing(since: Date)
        /// Ended, the first screen is not ready: the last frame stays.
        case holding
        case finished
    }

    private(set) var phase: Phase
    private var isReady = false
    private var hasEnded = false

    init(plays: Bool) {
        phase = plays ? .waiting : .finished
    }

    var isShowing: Bool { phase != .finished }

    /// The app came to the front: the clock starts, once.
    func begin(now: Date) {
        guard phase == .waiting else { return }
        phase = .playing(since: now)
    }

    /// The first screen can be shown (the saved session was read).
    func setReady(_ ready: Bool) {
        isReady = ready
        finishIfPossible()
    }

    /// The animation came to its last frame.
    func end() {
        guard isShowing else { return }
        hasEnded = true
        phase = .holding
        finishIfPossible()
    }

    /// Seconds since the beginning: 0 while it waits, the last frame once it ended.
    func time(at now: Date) -> TimeInterval {
        switch phase {
        case .waiting: 0
        case .playing(let since): min(max(now.timeIntervalSince(since), 0), BrandOpeningTimeline.duration)
        case .holding, .finished: BrandOpeningTimeline.duration
        }
    }

    private func finishIfPossible() {
        if hasEnded, isReady { phase = .finished }
    }
}
