//
//  PhotoTakenDate.swift
//  BelloHub
//

import Foundation
import ImageIO

/// The moment a picture says it was taken (EXIF), read once when she imports it and before the metadata is dropped. It
/// is the only thing kept from the metadata: without it a photo of last month would carry today's date, also on a post
/// her clients see (D143r).
enum PhotoTakenDate {
    /// Nil for a picture that does not say (a screenshot, one that came by message).
    static func read(from source: Data, timeZone: TimeZone) -> Date? {
        guard let imageSource = CGImageSourceCreateWithData(source as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(imageSource, 0, nil) as? [CFString: Any],
              let exif = properties[kCGImagePropertyExifDictionary] as? [CFString: Any] else { return nil }
        return date(
            original: exif[kCGImagePropertyExifDateTimeOriginal] as? String,
            offset: exif[kCGImagePropertyExifOffsetTimeOriginal] as? String, timeZone: timeZone
        )
    }

    /// EXIF writes "2026:11:20 14:30:00", and the offset ("+01:00") apart or not at all: then the clock is her own.
    static func date(original: String?, offset: String?, timeZone: TimeZone) -> Date? {
        guard let original else { return nil }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.isLenient = false
        if let offset {
            formatter.dateFormat = "yyyy:MM:dd HH:mm:ssxxx"
            if let date = formatter.date(from: original + offset) { return date }
        }
        formatter.dateFormat = "yyyy:MM:dd HH:mm:ss"
        formatter.timeZone = timeZone
        return formatter.date(from: original)
    }
}
