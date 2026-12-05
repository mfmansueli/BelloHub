//
//  VisitSavedPill.swift
//  BelloHub
//

import Foundation

/// When "Draft saved at 11:04" shows under the bar of "Register visit" (D172). A save that worked shows it for two
/// seconds, then it fades. A save that failed takes it away at once, because the line above the bottom bar says so. A
/// save still running leaves it as it is, so typing on does not make it blink. Pure, so the timing is tested with a
/// fixed clock.
struct VisitSavedPill: Equatable, Sendable {
    /// The moment of the save it tells.
    let savedAt: Date
    /// When it fades.
    let hidesAt: Date

    static let seconds: TimeInterval = 2

    /// The pill after the save's state changed to `state` at `now`. `holds` is `-uiToastHold` (DEBUG): it stays as
    /// long as a held toast, so a UI test can read it.
    static func next(
        after state: AutosaveState, current: VisitSavedPill?, now: Date, holds: Bool = false
    ) -> VisitSavedPill? {
        switch state {
        case .saved(let date):
            let shown = holds ? ToastTiming.uiTestHold : seconds
            return VisitSavedPill(savedAt: date, hidesAt: now.addingTimeInterval(shown))
        case .saving:
            return current.flatMap { $0.isVisible(at: now) ? $0 : nil }
        case .idle, .failed:
            return nil
        }
    }

    func isVisible(at now: Date) -> Bool { now < hidesAt }

    /// How long it still stays, never less than nothing.
    func remaining(at now: Date) -> TimeInterval { max(0, hidesAt.timeIntervalSince(now)) }
}
