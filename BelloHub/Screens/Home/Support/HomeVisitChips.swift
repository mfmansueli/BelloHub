//
//  HomeVisitChips.swift
//  BelloHub
//

/// Which visits of Home carry a status chip (D160, canvas inicio-2026-12): only what is not the normal course of a day.
/// Confirmed is the normal state before, and completed the normal state after; a row that said "Completed" beside
/// "Booked" showed two chips where the canvas shows one. Not confirmed, cancelled and no-show still say so. Pure.
enum HomeVisitChips {
    static func showsStatus(_ status: AppointmentStatus) -> Bool {
        switch status {
        case .booked, .cancelled, .noShow: true
        case .confirmed, .completed: false
        }
    }
}
