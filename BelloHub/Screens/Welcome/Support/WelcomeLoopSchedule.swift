//
//  WelcomeLoopSchedule.swift
//  BelloHub
//

import Foundation

/// The welcome loop's clock rules (D194): one continuous 15 s loop, played at 0.7x (about 21.4 s of real time a
/// round), six beats, and what Reduce Motion shows instead (a still of each beat's main moment, changing with a short
/// crossfade). One owner for the times, so the view, the stills and the tests agree.
enum WelcomeLoopSchedule {
    /// Seconds of one loop at its own speed.
    static let length = 15.0
    /// The owner's speed (canvas default 0.7x): the loop's 15 s take `realLength` seconds on screen.
    static let speed = 0.7
    /// Where the beats start, and the loop's end.
    static let boundaries: [Double] = [0, 2.5, 5, 7.5, 10.5, 13, 15]

    /// The stage draws at most this often while it moves (60 frames a second, also on a 120 Hz screen: the loop's
    /// slowest pieces gain nothing above it and the battery does).
    static let frameInterval = 1.0 / 60
    /// How often the stills check whether the next one is due.
    static let stillCheck = 0.25

    /// Real seconds of one round at `speed`.
    static var realLength: Double { length / speed }

    /// The loop's time after `elapsed` real seconds of playing at `speed`, from `start`.
    static func loopTime(elapsed: Double, from start: Double = 0, speed: Double = speed) -> Double {
        WelcomeLoopTrack.wrapped(start + elapsed * speed, length: length)
    }

    /// The beat on screen at `time`.
    static func beat(at time: Double) -> WelcomeLoopBeat {
        let moment = WelcomeLoopTrack.wrapped(time, length: length)
        return WelcomeLoopBeat.allCases.last { $0.start <= moment } ?? .booking
    }

    /// The beat whose caption is on screen at `time`: each caption comes in a moment before its beat (so its words
    /// rise with the action) and the first comes back over the last half second, where the record folds into the
    /// agenda.
    static func captionBeat(at time: Double) -> WelcomeLoopBeat {
        let moment = WelcomeLoopTrack.wrapped(time, length: length)
        if moment >= WelcomeLoopCaptionMotion.firstReturn { return .booking }
        return WelcomeLoopBeat.allCases.last { WelcomeLoopCaptionMotion.arrival(of: $0) <= moment } ?? .booking
    }

    /// The still shown at `time` with Reduce Motion: each beat's still holds for its whole beat.
    static func stillBeat(at time: Double) -> WelcomeLoopBeat {
        beat(at: time)
    }

    /// Real seconds a beat's still stays on screen at `speed`.
    static func stillDuration(of beat: WelcomeLoopBeat, speed: Double = speed) -> Double {
        (beat.end - beat.start) / speed
    }
}
