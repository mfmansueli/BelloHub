//
//  AppointmentActionLayout.swift
//  BelloHub
//

/// The actions of a visit: the one that leads, the quick ones and the rest. `AppointmentRoundActions` gives each its
/// place on the screen.
struct AppointmentActionLayout: Equatable, Sendable {
    let primary: AppointmentAction?
    let quick: [AppointmentAction]
    let secondary: [AppointmentAction]

    var all: [AppointmentAction] {
        (primary.map { [$0] } ?? []) + quick + secondary
    }
}
