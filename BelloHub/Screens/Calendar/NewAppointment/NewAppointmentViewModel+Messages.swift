//
//  NewAppointmentViewModel+Messages.swift
//  BelloHub
//

import Foundation

extension NewAppointmentViewModel {
    static var unavailableMessage: String {
        String(interface: LocalizedStringResource(
            "newAppointment.error.load",
            defaultValue: "We could not read your clients and services. Check that your iPhone is unlocked."
        ))
    }
}
