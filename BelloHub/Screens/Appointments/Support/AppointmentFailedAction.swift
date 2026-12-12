//
//  AppointmentFailedAction.swift
//  BelloHub
//

import Foundation

/// An action on the appointment that did not save (CV-AN4): the notice says which, nothing changed, and Try again
/// runs it once more.
enum AppointmentFailedAction: Equatable, Sendable {
    case complete
    case reopen
    case reminderSent
    case confirmed
    case keepTime

    /// "Couldn't mark it as done" for Done; the general words for the rest.
    var message: LocalizedStringResource {
        switch self {
        case .complete: LocalizedStringResource("beforeVisit.markFailed")
        case .reopen, .reminderSent, .confirmed, .keepTime: LocalizedStringResource("appointment.error.action")
        }
    }
}
