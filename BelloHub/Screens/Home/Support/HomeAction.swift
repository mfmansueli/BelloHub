//
//  HomeAction.swift
//  BelloHub
//

/// The round actions under Home's card (D162). The cases are in the order they stand, which never changes.
enum HomeAction: String, CaseIterable, Sendable {
    /// The booking on the card.
    case open
    /// A new booking.
    case book
    /// Write down a visit: the one under way, or a client she picks.
    case register
    /// Tell the client she is late.
    case late

    /// The ones that apply now. Book and Register always do; a visit brings Open and, when it is today, Late.
    static func shown(at moment: HomeMoment) -> [HomeAction] {
        allCases.filter { action in
            switch action {
            case .open: moment.hasVisit
            case .book, .register: true
            case .late: moment.canTellLate
            }
        }
    }
}
