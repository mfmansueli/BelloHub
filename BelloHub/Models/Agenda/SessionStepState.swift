//
//  SessionStepState.swift
//  BelloHub
//

/// Where one session of a plan stands.
enum SessionStepState: Equatable, Sendable {
    case done
    /// A visit linked to the plan holds a time for it.
    case booked
    /// The next one to book.
    case current
    case upcoming
}
