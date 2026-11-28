//
//  ImageIOPagePhotoEncoding.swift
//  BelloHub
//

import Foundation
import ImageIO

/// The page photo on the PHOTO-1 pipeline (`ImageIOPhotoProcessing`): ImageIO scales the avatar image so its shorter
/// side is `PagePhoto.side`, the centre square is cut (a photo from the library need not be square; the camera's is),
/// and the pixels are written as a new JPEG with only a compression quality, so no EXIF or location can travel. The
/// quality steps down until the data URI fits the server's limit; a 400 px square fits at the first step in practice.
struct ImageIOPagePhotoEncoding: PagePhotoEncoding {
    private static let qualities: [Double] = [0.8, 0.7, 0.6, 0.5, 0.4, 0.3]

    func pagePhoto(from source: Data) async -> Data? {
        await Task.detached(priority: .utility) { Self.encode(source) }.value
    }

    // MARK: - Private

    private static func encode(_ source: Data) -> Data? {
        guard let imageSource = CGImageSourceCreateWithData(source as CFData, nil),
              CGImageSourceGetCount(imageSource) > 0,
              let longest = scaledLongestSide(imageSource),
              let scaled = ImageIOPhotoProcessing.scaledImage(imageSource, side: longest),
              let square = centreSquare(scaled) else { return nil }
        for quality in qualities {
            guard let data = ImageIOPhotoProcessing.jpeg(square, quality: quality) else { return nil }
            if data.count <= PagePhoto.maxBytes { return data }
        }
        return nil
    }

    /// The longest side to ask ImageIO for so the shorter one lands on `PagePhoto.side` (never upscaled).
    private static func scaledLongestSide(_ source: CGImageSource) -> Int? {
        guard let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = properties[kCGImagePropertyPixelWidth] as? Int,
              let height = properties[kCGImagePropertyPixelHeight] as? Int,
              width > 0, height > 0 else { return nil }
        let shorter = min(width, height)
        let longer = max(width, height)
        guard shorter > PagePhoto.side else { return longer }
        return Int((Double(longer) * Double(PagePhoto.side) / Double(shorter)).rounded(.up))
    }

    private static func centreSquare(_ image: CGImage) -> CGImage? {
        let side = min(image.width, image.height, PagePhoto.side)
        guard side > 0 else { return nil }
        let rect = CGRect(x: (image.width - side) / 2, y: (image.height - side) / 2, width: side, height: side)
        return image.cropping(to: rect)
    }
}
