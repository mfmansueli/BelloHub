//
//  OnboardingViewModel+BookingSetup.swift
//  BelloHub
//

import Foundation

extension OnboardingViewModel {
    /// Best effort: the workspace is saved already, and what did not reach the booking setup is one she sets again in
    /// More, Booking page; failing the whole setup over it would be worse. Stores her "WhatsApp for clients" choice,
    /// her link (a returning professional's own, ENTRY-05, else Ready's unless taken), and where she sees clients with
    /// the address or the area (D115). The suggested week is not saved, so it stays a suggestion; its time between
    /// clients follows her mode (`TimeBetweenClients`). False when it did not save: Home says so (E11).
    func storeBookingSetup(timeZoneID: String) async -> Bool {
        guard let bookingSetup else { return true }
        do {
            if !bookingSetup.hasLoaded { try await bookingSetup.load(timeZoneID: timeZoneID) }
            var setup = bookingSetup.setup
            if let choice = clientWhatsAppChoice { setup.clientWhatsAppE164 = choice }
            if setup.slug == nil, let slug = slugToStore { setup.slug = slug }
            if let mode = draft.workplaceMode { setup.workplaceMode = mode }
            if workplaceMode.hasPlace, let location = draft.location { setup.location = location }
            if workplaceMode.visitsHomes, let area = cleanedServiceArea { setup.serviceArea = area }
            guard setup != bookingSetup.setup else { return true }
            try await bookingSetup.saveSetup(setup)
            return true
        } catch {
            return false
        }
    }
}
