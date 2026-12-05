//
//  PublishProfileRequest.swift
//  BelloHub
//

import Foundation

/// The request of `publishProfile` (firebase/functions/API.md section 6.2): the public page as a whole. The server
/// replaces the page with it, validates every field and ignores nothing it does not know (unknown keys are refused), so
/// the names here are the contract's. Only what she chose to show travels: no note, no client, nothing clinical.
struct PublishProfileRequest: Encodable, Equatable, Sendable {
    var profile: Profile

    struct Profile: Encodable, Equatable, Sendable {
        var displayName: String
        var businessName: String?
        var regionCode: String
        var timeZoneID: String
        var currencyCode: String
        /// Booking page languages, the business language first.
        var locales: [String]
        var credentials: [Credential]
        var services: [Service]
        /// D182: her category order; sent only once she ordered them.
        var categoryOrder: [String]?
        var addOns: [AddOn]
        var booking: Booking
        var policy: Policy
        /// One text per booking language, produced by `PolicyRuleText`.
        var rulesText: [String: String]
        var inboxKey: InboxPublicKey
        /// Her health form for the page (nil: the page offers no form, `getFormContext` answers NOT_FOUND).
        var intake: Intake?
        /// Where she works (nil: no address anywhere). The server keeps it out of the public page unless `visibility`
        /// is `public`.
        var location: Location?
        /// "WhatsApp for clients" (D62-1): every "message her" button of the page opens a chat with it. Nil: none.
        var whatsappE164: String?
        /// Her own photo, a `data:image/jpeg;base64,` URI of at most `PagePhoto.maxCharacters` (WEB-1, D109). Nil:
        /// the page shows her initials, and a photo published before goes, because the server replaces the page.
        var photo: String?
        /// Where she sees clients (D115, w5-onb contract): `studio`, `clientHomes` or `both`. Absent reads as studio.
        var visitMode: String?
        /// The area she covers for home visits, at most 80 characters. Absent: none.
        var serviceArea: String?
        /// The public city of her place (`BookingSetup.location?.city`); the street stays private.
        var city: String?
    }

    /// The address as `BusinessLocationFormat` writes it: the server and the page print these lines and links as they
    /// are, so there is one way to write an address.
    struct Location: Encodable, Equatable, Sendable {
        var lines: [String]
        var directions: String?
        var maps: Maps
        /// `confirmed` (only clients with a confirmed booking) or `public` (also the booking page).
        var visibility: String
    }

    struct Maps: Encodable, Equatable, Sendable {
        var apple: String
        var google: String
    }

    struct Credential: Encodable, Equatable, Sendable {
        var title: String
        var institution: String?
        var year: Int?
        var registrationNumber: String?
    }

    struct Service: Encodable, Equatable, Sendable {
        var id: String
        var name: String
        var category: String?
        var durationMinutes: Int
        var price: Price?
        /// D56: blocked before and after the visit, never shown; sent only when not 0.
        var prepMinutes: Int?
        var cleanupMinutes: Int?
        /// D56: she is free inside the visit for this long, from this many minutes after it starts.
        var processingStartMinutes: Int?
        var processingMinutes: Int?
        /// D62-12: the service asks for a patch test this many hours before the first visit. Information on the page,
        /// never a block; sent only when the service asks for one.
        var patchTestHoursBefore: Int?
        /// D183: the options in her order; sent only when the service has some.
        var options: [PublishedOption]?
        /// D183: `oneOrMore`; absent means one option.
        var optionChoice: String?
        /// D184: `package`; absent is a plain service.
        var kind: String?
        var package: Package?
    }

    /// D183: one option of a service (`Option` is the health form's).
    struct PublishedOption: Encodable, Equatable, Sendable {
        var id: String
        var name: String
        var minutes: Int
        /// Only when the service shows its price.
        var price: Decimal?
    }

    struct Package: Encodable, Equatable, Sendable {
        var serviceId: String
        var sessions: Int
        var intervalWeeks: Int
    }

    struct Price: Encodable, Equatable, Sendable {
        /// `show`, `startingFrom` or `onRequest`; a hidden price is not sent at all.
        var display: String
        var amount: Decimal?
    }

    struct AddOn: Encodable, Equatable, Sendable {
        var id: String
        var name: String
        var minutes: Int
        var priceText: String?
        /// D190: offered only with these services or the services of these categories; nil means every service.
        var showsWithServiceIDs: [String]?
        var showsWithCategories: [String]?
    }

    struct Booking: Encodable, Equatable, Sendable {
        var acceptingBookings: Bool
        var pausedUntil: Date?
        var requiresApproval: Bool
        var maxGuests: Int
        var maxDaysAhead: Int
    }

    struct Policy: Encodable, Equatable, Sendable {
        var freeWindowHours: Int
        var clientCanReschedule: Bool
        var maxReschedules: Int?
        var afterWindowCancel: String
        var afterWindowReschedule: String
        var askConfirmation: Bool
        var graceMinutes: Int
    }
}
