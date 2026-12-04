//
//  AvatarJPEGCheck.swift
//  BelloHub
//

import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Whether the bytes of an `avatar` item are a picture the app takes (D177): a JPEG that ImageIO reads, with a real
/// size no larger than `maxSide` on either side. The page sends 400 x 400 px; a little room is left for a page that
/// sends a bit more, never a full-size camera photo. Checking happens before anything is decoded at full size, and
/// the photo is then re-encoded by the avatar pipeline anyway (PHOTO-1), so no metadata survives.
enum AvatarJPEGCheck {
    static let maxSide = 1024

    static func isUsable(_ data: Data) -> Bool {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let type = CGImageSourceGetType(source) as String?, type == UTType.jpeg.identifier,
              CGImageSourceGetCount(source) == 1,
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = properties[kCGImagePropertyPixelWidth] as? Int,
              let height = properties[kCGImagePropertyPixelHeight] as? Int
        else { return false }
        guard (1...maxSide).contains(width), (1...maxSide).contains(height) else { return false }
        // The header can be right and the pixels broken: decode it once (small, so cheap).
        return CGImageSourceCreateImageAtIndex(source, 0, nil) != nil
    }
}
