//
//  PagePhoto.swift
//  BelloHub
//

import Foundation

/// Her own photo on her booking page (WEB-1, D109): the one rule for what the page may carry. It is the photo in her
/// own avatar circle, made into a small square JPEG with no metadata (`PagePhotoEncoding`), and it travels only when
/// "Show my photo on my booking page" is on (`BookingPageSettings.showsPhoto`). A client's photo never has a way in:
/// the publisher reads only the photo owned by her profile's id (`PagePhotoReader`).
enum PagePhoto {
    /// The side of the square, in pixels: the page's largest circle is 96 pt, so 400 px stays sharp at 3x and small.
    static let side = 400
    /// Equal to `photo: z.string().max(165_000)` in firebase/functions/src/contracts/profile.ts: a longer value
    /// would make the server refuse the whole page.
    static let maxCharacters = 165_000
    static let prefix = "data:image/jpeg;base64,"

    /// The most JPEG bytes whose data URI still fits `maxCharacters` (base64 writes 4 characters per 3 bytes).
    static var maxBytes: Int { (maxCharacters - prefix.count) / 4 * 3 }

    /// The value of the profile's `photo` field, or nil when there is nothing to send or it would not fit.
    static func dataURI(_ jpeg: Data) -> String? {
        guard !jpeg.isEmpty, jpeg.count <= maxBytes else { return nil }
        return prefix + jpeg.base64EncodedString()
    }

    /// What the page shows: her photo when she has one and chose to show it, nothing otherwise (the page then shows her
    /// initials, and a photo published before is removed, because the server replaces the whole page).
    static func published(_ jpeg: Data?, showsPhoto: Bool) -> String? {
        guard showsPhoto, let jpeg else { return nil }
        return dataURI(jpeg)
    }
}
