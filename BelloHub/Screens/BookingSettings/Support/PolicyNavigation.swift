//
//  PolicyNavigation.swift
//  BelloHub
//

/// The two policy screens link to each other (6.16 Cancellations and changes, 6.15 No-show protection). Pushing the
/// other one each time let the stack grow in a loop (SET-18); when a screen was opened from the other, its link goes
/// back instead, so the stack is never deeper than the two of them. Pure.
enum PolicyNavigation {
    enum Screen: Equatable, Sendable {
        case cancellation
        case noShow

        var related: Screen {
            switch self {
            case .cancellation: .noShow
            case .noShow: .cancellation
            }
        }
    }

    enum Link: Equatable, Sendable {
        /// Push the related screen (opened from it: `openedFrom` is this screen).
        case push
        /// The related screen is the one below: go back to it.
        case back
    }

    static func relatedLink(on screen: Screen, openedFrom origin: Screen?) -> Link {
        origin == screen.related ? .back : .push
    }
}
