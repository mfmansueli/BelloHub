//
//  ImageIOPagePhotoEncodingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers

@Suite("ImageIOPagePhotoEncoding")
struct ImageIOPagePhotoEncodingTests {
    /// A JPEG of `width` x `height` carrying a GPS position and an EXIF date, like a photo from the camera.
    private func makeJPEG(width: Int, height: Int) throws -> Data {
        let context = try #require(CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ))
        context.setFillColor(CGColor(red: 0.9, green: 0.4, blue: 0.3, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        let image = try #require(context.makeImage())
        let data = NSMutableData()
        let destination = try #require(
            CGImageDestinationCreateWithData(data, UTType.jpeg.identifier as CFString, 1, nil)
        )
        let metadata: [CFString: Any] = [
            kCGImagePropertyGPSDictionary: [kCGImagePropertyGPSLatitude: 38.7, kCGImagePropertyGPSLongitude: 9.1],
            kCGImagePropertyExifDictionary: [kCGImagePropertyExifDateTimeOriginal: "2026:11:28 10:00:00"]
        ]
        CGImageDestinationAddImage(destination, image, metadata as CFDictionary)
        #expect(CGImageDestinationFinalize(destination))
        return data as Data
    }

    private func properties(_ data: Data) throws -> [CFString: Any] {
        let source = try #require(CGImageSourceCreateWithData(data as CFData, nil))
        return try #require(CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any])
    }

    @Test("A wide photo becomes a 400 px square JPEG that fits the server's limit, with no location or EXIF")
    func squareSmallNoMetadata() async throws {
        let source = try makeJPEG(width: 1024, height: 768)
        #expect(try properties(source)[kCGImagePropertyGPSDictionary] != nil)

        let page = try #require(await ImageIOPagePhotoEncoding().pagePhoto(from: source))
        let shown = try properties(page)
        #expect(shown[kCGImagePropertyPixelWidth] as? Int == PagePhoto.side)
        #expect(shown[kCGImagePropertyPixelHeight] as? Int == PagePhoto.side)
        #expect(shown[kCGImagePropertyGPSDictionary] == nil)
        let exif = shown[kCGImagePropertyExifDictionary] as? [CFString: Any]
        #expect(exif?[kCGImagePropertyExifDateTimeOriginal] == nil)
        #expect(page.count <= PagePhoto.maxBytes)
        #expect(PagePhoto.dataURI(page) != nil)
    }

    @Test("A small photo is never scaled up, only cut square")
    func neverUpscaled() async throws {
        let page = try #require(await ImageIOPagePhotoEncoding().pagePhoto(from: try makeJPEG(width: 200, height: 300)))
        let shown = try properties(page)
        #expect(shown[kCGImagePropertyPixelWidth] as? Int == 200)
        #expect(shown[kCGImagePropertyPixelHeight] as? Int == 200)
    }

    @Test("Bytes that are not an image give no page photo")
    func unreadable() async {
        #expect(await ImageIOPagePhotoEncoding().pagePhoto(from: Data([1, 2, 3])) == nil)
    }
}
