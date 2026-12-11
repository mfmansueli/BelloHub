//
//  NewAppointmentMissing.swift
//  BelloHub
//

/// What the corner Book still needs (CV-NA3), in the screen's order. A tap with something missing scrolls to it and
/// the line under it says what; the button itself never dims or renames (CV-R2).
enum NewAppointmentMissing: Equatable, Sendable {
    case client
    case service
    case time
}
