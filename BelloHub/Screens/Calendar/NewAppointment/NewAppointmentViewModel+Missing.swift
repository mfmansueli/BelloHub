//
//  NewAppointmentViewModel+Missing.swift
//  BelloHub
//

import Foundation

extension NewAppointmentViewModel {
    /// Whether Book can book now. The button never reads this to dim itself (CV-NA3): `book()` says what is missing.
    var canBook: Bool {
        missing == nil && !needsOptions && !exceedsMaximumDuration && !isSaving
    }

    /// The first thing Book still needs, top to bottom (CV-NA3); nil when the visit can be booked.
    var missing: NewAppointmentMissing? {
        if clientID == nil { return .client }
        if selectedService == nil { return .service }
        if start == nil { return .time }
        return nil
    }

    /// The line under the Client row after a Book tap without a client.
    var showsClientHint: Bool { showsMissing && clientID == nil }

    /// The line under Date and time after a Book tap without a time.
    var showsTimeHint: Bool { showsMissing && start == nil }
}
