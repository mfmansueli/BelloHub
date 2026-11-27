//
//  PublishPayloads+Offline.swift
//  BelloHub
//

import Foundation

/// A page that exists but takes no bookings: taken offline by her, or left with nothing to book.
extension PublishPayloads {
    /// Why a published page takes no bookings although she did not pause it, or nil: with no service switched on there
    /// is nothing to book.
    static func closedReason(_ inputs: PublishInputs) -> PublishFailure? {
        offeredServices(inputs.services).isEmpty ? .needsService : nil
    }

    /// The page "taken offline": the same page, not taking bookings and with no return date (D15's pause).
    static func offlineProfile(
        _ inputs: PublishInputs, now: Date, previousServices: [PublishProfileRequest.Service] = []
    ) -> PublishProfileRequest {
        var request = profile(inputs, now: now, previousServices: previousServices)
        request.profile.booking.acceptingBookings = false
        request.profile.booking.pausedUntil = nil
        return request
    }
}
