//
//  PagePhotoEncoding.swift
//  BelloHub
//

import Foundation

/// Makes the photo in her avatar circle into the booking page's photo (WEB-1): a `PagePhoto.side` square JPEG of at
/// most `PagePhoto.maxBytes`, re-encoded from bare pixels so no metadata survives. Behind a protocol so the
/// publishing tests can check what travels without decoding images.
protocol PagePhotoEncoding: Sendable {
    /// The page photo made from `source` (her stored avatar image), or nil when it cannot be read or made small enough.
    func pagePhoto(from source: Data) async -> Data?
}
