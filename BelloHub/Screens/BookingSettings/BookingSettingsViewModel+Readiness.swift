//
//  BookingSettingsViewModel+Readiness.swift
//  BelloHub
//

import Foundation

/// The "Before going online" checklist of Booking page (D115): the same `BookingReadiness` as the setup's Ready step,
/// and what Go online opens first when something required is missing (`GoOnlineMinimums`, D215).
extension BookingSettingsViewModel {
    var activeServiceCount: Int { services.filter(\.isActive).count }

    /// A saved link is hers on the server (it was checked when she saved it), so it reads as available. Services count
    /// only when a client can book them (a time and a price, or "price on request").
    var readiness: BookingReadiness {
        BookingReadiness.evaluate(
            slug: setup.slug, linkCheck: setup.slug == nil ? .unknown : .available, setup: setup,
            activeServices: hasReadServices ? GoOnlineMinimums.bookable(services).count : activeServiceCount,
            hoursAreStarter: hoursAreStarter, hasBookableDay: GoOnlineMinimums.hasBookableDay(availability)
        )
    }

    /// What her page still needs, in the order Go online opens it. Empty until the services were read, so the button
    /// never sends her to Services for a list that is still loading.
    var missingMinimums: [GoOnlineMinimums.Item] {
        guard hasReadServices else { return [] }
        return GoOnlineMinimums.missing(
            hasName: GoOnlineMinimums.hasName(displayName: displayName, businessName: businessName),
            setup: setup, services: services, availability: availability
        )
    }
}
