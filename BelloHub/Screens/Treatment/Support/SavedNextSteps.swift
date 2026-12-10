//
//  SavedNextSteps.swift
//  BelloHub
//

import Foundation

/// The steps of "What now" once a visit is registered (D163, S1), in the order she would do them: book the return,
/// send the aftercare with the check-in link (a visit with a booking), and after a reaction she noted: write it down
/// and be reminded tomorrow. The post of the before and after, while the visit has a pair (D143j), comes last (10Q):
/// what the client needs goes first. A step that does not apply is not there. Marking the booking done is a card of its
/// own above them. Follow-up photos (P8, F14, D248) follow the aftercare, when she has a form that asks for photos.
/// Bello Hub never judges the reaction; it only offers what she may want to do. Pure.
enum SavedNextSteps {
    enum Step: Hashable, Sendable {
        case createPost
        case sendAftercare
        case followUpPhotos
        case bookReturn
        case logReaction
        case remindTomorrow
    }

    static func make(
        hasPair: Bool = false, hasBooking: Bool, withReaction: Bool, canRemind: Bool, asksPhotos: Bool = false
    ) -> [Step] {
        var steps = [Step.bookReturn]
        if hasBooking { steps.append(.sendAftercare) }
        if asksPhotos { steps.append(.followUpPhotos) }
        if withReaction {
            steps.append(.logReaction)
            if canRemind { steps.append(.remindTomorrow) }
        }
        if hasPair { steps.append(.createPost) }
        return steps
    }

    /// The one to do next: the first that is not done.
    static func current(_ steps: [Step], done: Set<Step>) -> Step? {
        steps.first { !done.contains($0) }
    }
}
