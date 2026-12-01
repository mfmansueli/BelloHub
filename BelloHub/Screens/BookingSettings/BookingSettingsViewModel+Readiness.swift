//
//  BookingSettingsViewModel+Readiness.swift
//  BelloHub
//

import Foundation

/// The "Before going online" checklist of Booking page (D115): the same `BookingReadiness` as the setup's Ready step.
extension BookingSettingsViewModel {
    var activeServiceCount: Int { services.filter(\.isActive).count }

    /// A saved link is hers on the server (it was checked when she saved it), so it reads as available.
    var readiness: BookingReadiness {
        BookingReadiness.evaluate(
            slug: setup.slug, linkCheck: setup.slug == nil ? .unknown : .available, setup: setup,
            activeServices: activeServiceCount, hoursAreStarter: hoursAreStarter
        )
    }
}
