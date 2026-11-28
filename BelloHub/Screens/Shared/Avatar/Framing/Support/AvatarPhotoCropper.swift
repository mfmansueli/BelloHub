//
//  AvatarPhotoCropper.swift
//  BelloHub
//

import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// The image work of the Move and scale step (PHOTO-2), on ImageIO only and off the main actor: it reads a photo for
/// the step (its upright size and a preview), and cuts the framed square out of the source. The square then goes
/// through `AvatarPhotoService.setPhoto` like any photo, whose pipeline (`ImageIOPhotoProcessing.avatar`) scales it,
/// strips every piece of metadata and seals it in the vault. No file, no photo library, no network: bytes in, bytes
/// out.
enum AvatarPhotoCropper {
    /// The preview's longest side: sharp at the step's deeper zooms on a 3x screen, and about 25 MB decoded at most.
    static let previewSide = 2560
    /// The square is written at near-original quality, since the pipeline compresses it again.
    static let quality = 0.95

    /// The photo for the step, or nil when the bytes are not an image the system can read.
    static func prepare(_ source: Data) async -> AvatarFramingPhoto? {
        await Task.detached(priority: .userInitiated) { () -> AvatarFramingPhoto? in
            guard let imageSource = CGImageSourceCreateWithData(source as CFData, nil),
                  CGImageSourceGetCount(imageSource) > 0,
                  let pixelSize = uprightPixelSize(of: imageSource),
                  let preview = decode(imageSource, maxPixelSide: previewSide) else { return nil }
            return AvatarFramingPhoto(source: source, preview: preview, pixelSize: pixelSize)
        }.value
    }

    /// The square `rect` frames (an `AvatarFraming.cropRect`) as JPEG bytes with no metadata, about `side` pixels:
    /// the source is decoded only as large as the square needs (a 48 MP photo is not decoded whole for a small face),
    /// and never scaled up. Throws `PhotoProcessingError`.
    static func crop(
        _ source: Data, to rect: CGRect, side: Int = ImageIOPhotoProcessing.avatar.longestSide
    ) async throws -> Data {
        try await Task.detached(priority: .userInitiated) {
            try run(source, rect: rect, side: side)
        }.value
    }

    // MARK: - Private

    private static func run(_ source: Data, rect: CGRect, side: Int) throws -> Data {
        guard let imageSource = CGImageSourceCreateWithData(source as CFData, nil),
              CGImageSourceGetCount(imageSource) > 0,
              let pixelSize = uprightPixelSize(of: imageSource) else { throw PhotoProcessingError.unreadable }
        let longest = max(pixelSize.width, pixelSize.height)
        let framedSide = max(1, rect.width * pixelSize.width)
        let decodedSide = min(longest, (longest * CGFloat(side) / framedSide).rounded(.up))
        guard let image = decode(imageSource, maxPixelSide: Int(decodedSide)) else {
            throw PhotoProcessingError.unreadable
        }
        let pixels = AvatarFraming.pixelRect(for: rect, in: CGSize(width: image.width, height: image.height))
        guard let square = image.cropping(to: pixels), let data = jpeg(square) else {
            throw PhotoProcessingError.encodingFailed
        }
        return data
    }

    /// The size the photo shows at: the orientation tags 5 to 8 turn it a quarter, so width and height swap.
    private static func uprightPixelSize(of source: CGImageSource) -> CGSize? {
        guard let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = properties[kCGImagePropertyPixelWidth] as? Int,
              let height = properties[kCGImagePropertyPixelHeight] as? Int,
              width > 0, height > 0 else { return nil }
        let orientation = properties[kCGImagePropertyOrientation] as? UInt32 ?? 1
        return (5...8).contains(orientation)
            ? CGSize(width: height, height: width) : CGSize(width: width, height: height)
    }

    /// The photo upright with its longest side at most `maxPixelSide` (never larger than the photo);
    /// `kCGImageSourceCreateThumbnailWithTransform` bakes the orientation into the pixels.
    private static func decode(_ source: CGImageSource, maxPixelSide: Int) -> CGImage? {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: max(1, maxPixelSide)
        ]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }

    /// JPEG bytes of the bare pixels: the destination is given only the compression quality, no metadata.
    private static func jpeg(_ image: CGImage) -> Data? {
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(data, UTType.jpeg.identifier as CFString, 1, nil)
        else { return nil }
        let options: [CFString: Any] = [kCGImageDestinationLossyCompressionQuality: quality]
        CGImageDestinationAddImage(destination, image, options as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return data as Data
    }
}
