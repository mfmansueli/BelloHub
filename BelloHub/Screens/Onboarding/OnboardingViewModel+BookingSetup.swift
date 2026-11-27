//
//  OnboardingViewModel+BookingSetup.swift
//  BelloHub
//

import Foundation

extension OnboardingViewModel {
    /// Best effort: the workspace is saved already, and a number that did not reach the booking setup is one she sets
    /// again in More, Booking page, WhatsApp for clients; failing the whole setup over it would be worse. A returning
    /// professional's address goes in too (ENTRY-05), so Booking page shows her link and not "choose an address".
    /// False when there was something to store and it did not save: Home says so (E11; it used to be swallowed).
    func storeBookingSetup(timeZoneID: String) async -> Bool {
        let choice = clientWhatsAppChoice
        let slug = returningAccount?.slug
        guard choice != nil || slug != nil, let bookingSetup else { return true }
        do {
            if !bookingSetup.hasLoaded { try await bookingSetup.load(timeZoneID: timeZoneID) }
            var setup = bookingSetup.setup
            if let choice { setup.clientWhatsAppE164 = choice }
            if setup.slug == nil, let slug { setup.slug = slug }
            try await bookingSetup.saveSetup(setup)
            return true
        } catch {
            return false
        }
    }
}
