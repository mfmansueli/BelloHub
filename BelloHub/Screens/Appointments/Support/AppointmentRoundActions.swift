//
//  AppointmentRoundActions.swift
//  BelloHub
//

/// Where each action of a booking stands (D166, D169): the main step in the pinned button, up to four other ones round,
/// always in the same order, and the rest under the page. It moves what `AppointmentActionRules` allows and decides
/// nothing else.
struct AppointmentRoundActions: Equatable, Sendable {
    /// The pinned one; nil more than an hour ahead, when nothing leads.
    let main: AppointmentAction?
    /// The record, the message, the clock (Late, then Completed), the time (Reschedule or a new booking).
    let round: [AppointmentAction]
    /// The rest, the safe ones first.
    let rest: [AppointmentAction]

    init(_ layout: AppointmentActionLayout) {
        let others = layout.all.filter { $0 != layout.primary }
        let places: [[AppointmentAction]] = [
            [.registerVisit, .continueRecord, .openRecord], [.message], [.complete, .runningLate],
            [.reschedule, .bookAgain]
        ]
        let round = places.compactMap { place in place.first(where: others.contains) }
        let rest = others.filter { !round.contains($0) }
        main = layout.primary
        self.round = round
        self.rest = rest.filter { !$0.isDestructive } + rest.filter(\.isDestructive)
    }
}
