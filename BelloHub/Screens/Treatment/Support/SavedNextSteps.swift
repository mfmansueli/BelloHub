//
//  SavedNextSteps.swift
//  BelloHub
//

import Foundation

/// The rows of "Next steps" once a visit is registered (the approved prototype), in the order she would do them: the
/// post of the before and after while the visit has a pair (D143j, the canvas), send the aftercare with the check-in
/// link (a visit with a booking), book the return, mark the booking done while it is still open, and after a reaction
/// she noted: write it down (the note offers a check visit of its own) and be reminded tomorrow. Booking is here once:
/// a second row read as the same step in half the languages. After a reaction the post comes last: what the client
/// needs goes first. Bello Hub never judges the reaction; it only offers what she may want to do. Pure.
enum SavedNextSteps {
    enum Step: Hashable, Sendable {
        case createPost
        case sendAftercare
        case bookReturn
        case markDone
        case logReaction
        case remindTomorrow
    }

    static func make(
        hasPair: Bool = false, hasBooking: Bool, offersMarkDone: Bool, withReaction: Bool, canRemind: Bool
    ) -> [Step] {
        var steps: [Step] = []
        if hasPair, !withReaction { steps.append(.createPost) }
        if hasBooking { steps.append(.sendAftercare) }
        steps.append(.bookReturn)
        if offersMarkDone { steps.append(.markDone) }
        if withReaction {
            steps.append(.logReaction)
            if canRemind { steps.append(.remindTomorrow) }
        }
        if hasPair, withReaction { steps.append(.createPost) }
        return steps
    }
}
