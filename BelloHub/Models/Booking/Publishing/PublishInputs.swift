//
//  PublishInputs.swift
//  BelloHub
//

import Foundation

/// Everything the page and the availability are made from, read from the vault in one go. `PublishPayloads` turns it
/// into
/// the two requests; keeping it a plain value makes that step pure and the publisher testable without a vault.
struct PublishInputs: Equatable, Sendable {
    var profile: ProfessionalProfile
    var services: [Service]
    var addOns: [AddOn]
    var credentials: [Credential]
    var setup: BookingSetup
    var availability: AvailabilitySettings
    /// Her agenda from a little before now to the end of the booking window; the builder keeps only what the server
    /// needs.
    var appointments: [Appointment]
    var blocks: [TimeBlock]
    var inboxKey: InboxPublicKey
    /// Her health form and its wording in the booking languages; nil publishes the page without a form.
    var healthForm: HealthFormPublication?
    /// G7 (D200): the consent her booking page asks for after the health form (`BookingConsentChoice`).
    var bookingConsent: PublicConsent?
    /// The phone she signs in with: her clients' WhatsApp until she chooses another number (`ClientWhatsApp`).
    var signInPhoneE164: String?
    /// HER OWN avatar photo as the page's square JPEG (`PagePhotoReader`), read only while "Show my photo on my
    /// booking page" is on; nil when she has none. Never a client's photo: the reader takes only her profile's id.
    var ownPhotoJPEG: Data?
    /// Her reminder time (`NotificationPrefs.reminderTimeMinutes`), from her notification prefs (shared in her vault, D216).
    var reminderTimeMinutes = NotificationPrefs.standard.reminderTimeMinutes
}
