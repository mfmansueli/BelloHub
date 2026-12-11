//
//  NewAppointmentViewModel+Discard.swift
//  BelloHub
//

import Foundation

extension NewAppointmentViewModel {
    /// What she chose in the form; Cancel compares it with what the form opened on (W10, docs/flows/daily-work.md).
    struct Choices: Equatable {
        let clientID: UUID?
        let serviceID: UUID?
        let start: Date?
        let addOnIDs: Set<UUID>
        let guestNames: [String]
        let visitType: VisitType
        let sessionPlanID: UUID?
        let note: String
    }

    /// W07: what came of putting a visit made by hand on her booking page.
    enum PageRegistration: Equatable {
        /// The server could not be reached; it is retried and goes out when she is online.
        case waiting
        /// The server refused it; the appointment screen offers Try again.
        case failed
    }

    var choices: Choices {
        Choices(
            clientID: clientID, serviceID: serviceID, start: start, addOnIDs: addOnIDs, guestNames: guestNames,
            visitType: visitType, sessionPlanID: sessionPlanID, note: note
        )
    }

    /// Cancel would drop something she chose: the sheet asks first and cannot be swiped away.
    var hasUnsavedChoices: Bool {
        guard !didBook, let openingChoices else { return false }
        return choices != openingChoices
    }
}
