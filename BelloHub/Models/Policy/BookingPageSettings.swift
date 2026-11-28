//
//  BookingPageSettings.swift
//  BelloHub
//

import Foundation

/// Switches of the public booking page.
struct BookingPageSettings: Hashable, Codable, Sendable {
    var acceptingBookings: Bool
    /// When paused, the day the page opens again.
    var pausedUntil: Date?
    /// A new client's first booking waits for her approval.
    var confirmNewClients: Bool
    /// Guests a client can bring per booking: 0 to 2.
    var maxGuests: Int
    /// "Show my photo on my booking page" (WEB-1, D109): her own avatar photo next to her name on the page. On by
    /// default; a setting stored before it reads as on.
    var showsPhoto = true

    static let guestRange = 0...2

    static let standard = BookingPageSettings(
        acceptingBookings: true, pausedUntil: nil, confirmNewClients: false, maxGuests: 0
    )
}

extension BookingPageSettings {
    private enum CodingKeys: String, CodingKey {
        case acceptingBookings, pausedUntil, confirmNewClients, maxGuests, showsPhoto
    }

    /// Settings saved before `showsPhoto` existed have no such key: they read as showing the photo.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        acceptingBookings = try container.decode(Bool.self, forKey: .acceptingBookings)
        pausedUntil = try container.decodeIfPresent(Date.self, forKey: .pausedUntil)
        confirmNewClients = try container.decode(Bool.self, forKey: .confirmNewClients)
        maxGuests = try container.decode(Int.self, forKey: .maxGuests)
        showsPhoto = try container.decodeIfPresent(Bool.self, forKey: .showsPhoto) ?? true
    }
}
