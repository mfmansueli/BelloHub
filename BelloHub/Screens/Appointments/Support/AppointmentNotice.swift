//
//  AppointmentNotice.swift
//  BelloHub
//

import Foundation

/// A notice about the booking itself on the appointment screen, in the order it shows (D125: one notice per place, the
/// most serious first, the rest folded under it by `NoticeStack`). Computed from the visit, so each one leaves as
/// soon as it is resolved. Allergies are not here: they are Important to know in the client header (D127).
enum AppointmentNotice: String, Identifiable, Sendable {
    /// The time is also taken on her booking page (level 3: a double booking).
    case bookingConflict
    /// The booking page refused her move (level 3: the visit stays at the other time).
    case moveRefused
    /// The visit did not reach her booking page; it is saved on the iPhone (level 2: try again).
    case bookingFailed

    var id: String { rawValue }

    /// What shows for this visit, most serious first. A visit that no longer holds its time has none.
    static func ordered(for appointment: Appointment) -> [AppointmentNotice] {
        guard appointment.status.holdsTime else { return [] }
        var notices: [AppointmentNotice] = []
        if appointment.manualBookingSyncIssue == .conflict { notices.append(.bookingConflict) }
        if appointment.moveRefusal != nil { notices.append(.moveRefused) }
        if appointment.manualBookingSyncIssue == .failed { notices.append(.bookingFailed) }
        return notices
    }
}
