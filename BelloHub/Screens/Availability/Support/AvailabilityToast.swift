//
//  AvailabilityToast.swift
//  BelloHub
//

import Foundation

/// The words of the Availability toasts (docs/plans/toasts.md S07-S15). A sheet that closes leaves nothing on the list
/// that says the change was kept, so the toast says it; the failures say what did not happen.
enum AvailabilityToast: CaseIterable {
    case hoursSaved
    case breakSaved
    case breakDeleted
    case dayOffSaved
    case dayOffDeleted
    /// The closing-hours review saved her new hours; the visits outside them stay booked.
    case hoursSavedVisitsStay
    /// The closing-hours review could not save; the sheet stays open.
    case hoursNotSaved
    /// Her booked visits could not be read, so a change that might leave some outside her hours was not saved (S15).
    case visitsUnchecked

    var message: String {
        String(interface: resource)
    }

    private var resource: LocalizedStringResource {
        switch self {
        case .hoursSaved: LocalizedStringResource("toast.availability.hoursSaved", defaultValue: "Hours saved")
        case .breakSaved: LocalizedStringResource("toast.availability.breakSaved", defaultValue: "Break saved")
        case .breakDeleted: LocalizedStringResource("toast.availability.breakDeleted", defaultValue: "Break deleted")
        case .dayOffSaved: LocalizedStringResource("toast.availability.dayOffSaved", defaultValue: "Day off saved")
        case .dayOffDeleted:
            LocalizedStringResource("toast.availability.dayOffDeleted", defaultValue: "Day off deleted")
        case .hoursSavedVisitsStay:
            LocalizedStringResource(
                "toast.availability.hoursSavedVisitsStay", defaultValue: "Hours saved · booked visits stay"
            )
        case .hoursNotSaved:
            LocalizedStringResource("toast.availability.hoursNotSaved", defaultValue: "Couldn't save your hours")
        case .visitsUnchecked:
            LocalizedStringResource(
                "toast.availability.visitsUnchecked", defaultValue: "Couldn't check your booked visits"
            )
        }
    }
}
