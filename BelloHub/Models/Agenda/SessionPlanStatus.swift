//
//  SessionPlanStatus.swift
//  BelloHub
//

import Foundation

/// Where a plan stands as a whole, for the lists and the screen. One owner: the reminder, New appointment and the
/// visit form offer only `active` plans.
enum SessionPlanStatus: Equatable, Sendable {
    /// Sessions to go and she has not ended it.
    case active
    /// Every session is done; she has not said it is finished (she may still add a session).
    case allDone
    case finished
    case stopped

    static func of(_ plan: SessionPlan, progress: SessionPlanProgress) -> SessionPlanStatus {
        switch plan.ending {
        case .finished: .finished
        case .stopped: .stopped
        case nil: progress.isFinished ? .allDone : .active
        }
    }

    var isActive: Bool { self == .active }
}
