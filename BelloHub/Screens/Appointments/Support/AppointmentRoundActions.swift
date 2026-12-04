//
//  AppointmentRoundActions.swift
//  BelloHub
//

/// Where each action of a booking stands (D166): up to four round ones, always in the same places, the next step in
/// orange, and the rest under the page. It moves what `AppointmentActionRules` allows and decides nothing else.
struct AppointmentRoundActions: Equatable, Sendable {
    /// The record, the message, the clock (Late, then Completed), the time (Reschedule or a new booking).
    let round: [AppointmentAction]
    /// The orange one: what leads, or the message when nothing does, as on the client's record.
    let main: AppointmentAction
    /// The rest, the safe ones first.
    let rest: [AppointmentAction]

    init(_ layout: AppointmentActionLayout) {
        let all = layout.all
        let places: [[AppointmentAction]] = [
            [.registerVisit, .continueRecord, .openRecord], [.message], [.complete, .runningLate],
            [.reschedule, .bookAgain]
        ]
        let round = places.compactMap { place in place.first(where: all.contains) }
        let rest = all.filter { !round.contains($0) }
        self.round = round
        main = layout.primary ?? .message
        self.rest = rest.filter { !$0.isDestructive } + rest.filter(\.isDestructive)
    }
}
