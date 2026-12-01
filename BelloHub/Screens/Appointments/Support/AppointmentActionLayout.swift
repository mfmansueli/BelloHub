//
//  AppointmentActionLayout.swift
//  BelloHub
//

/// The actions of a visit: one main button pinned at the bottom, then the stacked buttons under the content, the
/// quick ones before the rest (`AppointmentActionsSection` draws both groups in one look).
struct AppointmentActionLayout: Equatable, Sendable {
    let primary: AppointmentAction?
    let quick: [AppointmentAction]
    let secondary: [AppointmentAction]

    var all: [AppointmentAction] {
        (primary.map { [$0] } ?? []) + quick + secondary
    }
}
