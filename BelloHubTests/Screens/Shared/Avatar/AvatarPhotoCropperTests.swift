//
//  AvatarPhotoCropperTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import ImageIO
import Testing
import UIKit

@Suite("AvatarPhotoCropper")
struct AvatarPhotoCropperTests {
    /// A JPEG whose left half is red and right half blue, with GPS and a camera model that must not survive, and an
    /// EXIF orientation when given.
    private func makeSource(width: Int = 400, height: Int = 200, orientation: Int? = nil) throws -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format)
        let image = renderer.image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: width / 2, height: height))
            UIColor.blue.setFill()
            context.fill(CGRect(x: width / 2, y: 0, width: width - width / 2, height: height))
        }
        let data = NSMutableData()
        let destination = try #require(CGImageDestinationCreateWithData(data, "public.jpeg" as CFString, 1, nil))
        var properties: [CFString: Any] = [
            kCGImagePropertyGPSDictionary: [kCGImagePropertyGPSLatitude: 51.5, kCGImagePropertyGPSLatitudeRef: "N"],
            kCGImagePropertyTIFFDictionary: [kCGImagePropertyTIFFModel: "iPhone"]
        ]
        if let orientation { properties[kCGImagePropertyOrientation] = orientation }
        CGImageDestinationAddImage(destination, try #require(image.cgImage), properties as CFDictionary)
        #expect(CGImageDestinationFinalize(destination))
        return data as Data
    }

    private func image(from data: Data) throws -> CGImage {
        let source = try #require(CGImageSourceCreateWithData(data as CFData, nil))
        return try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
    }

    private func properties(of data: Data) throws -> [CFString: Any] {
        let source = try #require(CGImageSourceCreateWithData(data as CFData, nil))
        return try #require(CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any])
    }

    /// The red and blue in the middle of `image`, 0 to 255 (the test photos are red and blue).
    private func centreColour(of image: CGImage) throws -> (red: Int, blue: Int) {
        var pixel = [UInt8](repeating: 0, count: 4)
        let context = try #require(CGContext(
            data: &pixel, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.interpolationQuality = .none
        let width = CGFloat(image.width)
        let height = CGFloat(image.height)
        context.draw(image, in: CGRect(x: -width / 2 + 0.5, y: -height / 2 + 0.5, width: width, height: height))
        return (Int(pixel[0]), Int(pixel[2]))
    }

    @Test("Preparing reads the photo's upright size and a preview no larger than the preview side")
    func prepare() async throws {
        let photo = try #require(await AvatarPhotoCropper.prepare(try makeSource(width: 3000, height: 1000)))

        #expect(photo.pixelSize == CGSize(width: 3000, height: 1000))
        #expect(photo.preview.width == AvatarPhotoCropper.previewSide)
        #expect(await AvatarPhotoCropper.prepare(Data([1, 2, 3])) == nil)
    }

    @Test("The framed square is cut from the source: the right half of a red and blue photo is blue")
    func cropsTheFramedSquare() async throws {
        let source = try makeSource()

        let data = try await AvatarPhotoCropper.crop(source, to: CGRect(x: 0.5, y: 0, width: 0.5, height: 1))
        let square = try image(from: data)

        #expect(square.width == 200 && square.height == 200, "never scaled up past the source")
        let colour = try centreColour(of: square)
        #expect(colour.blue > 200 && colour.red < 60)
    }

    @Test("A large photo is decoded only as large as the square needs")
    func decodesToTheNeededSize() async throws {
        let source = try makeSource(width: 4000, height: 2000)

        let data = try await AvatarPhotoCropper.crop(source, to: CGRect(x: 0, y: 0, width: 0.5, height: 1), side: 500)

        let square = try image(from: data)
        #expect(square.width == 500 && square.height == 500)
        #expect(try centreColour(of: square).red > 200)
    }

    @Test("A photo turned by its EXIF orientation is framed the way it shows")
    func honoursOrientation() async throws {
        // Orientation 6: shown turned a quarter clockwise, so the red left half shows on top.
        let source = try makeSource(width: 400, height: 200, orientation: 6)

        let photo = try #require(await AvatarPhotoCropper.prepare(source))
        #expect(photo.pixelSize == CGSize(width: 200, height: 400))
        let top = try await AvatarPhotoCropper.crop(source, to: CGRect(x: 0, y: 0, width: 1, height: 0.5))
        #expect(try centreColour(of: image(from: top)).red > 200)
        let bottom = try await AvatarPhotoCropper.crop(source, to: CGRect(x: 0, y: 0.5, width: 1, height: 0.5))
        #expect(try centreColour(of: image(from: bottom)).blue > 200)
    }

    @Test("The square carries no metadata: no location, no camera model, no orientation tag")
    func stripsMetadata() async throws {
        let source = try makeSource(orientation: 6)
        #expect(try properties(of: source)[kCGImagePropertyGPSDictionary] != nil, "the test source carries GPS")

        let square = try await AvatarPhotoCropper.crop(source, to: CGRect(x: 0, y: 0, width: 1, height: 0.5))

        let found = try properties(of: square)

        #expect(found[kCGImagePropertyGPSDictionary] == nil)
        let tiff = found[kCGImagePropertyTIFFDictionary] as? [CFString: Any]
        #expect(tiff?[kCGImagePropertyTIFFModel] == nil)
        #expect((found[kCGImagePropertyOrientation] as? Int ?? 1) == 1)
    }

    @Test("Bytes that are not an image are refused")
    func unreadable() async {
        await #expect(throws: PhotoProcessingError.unreadable) {
            try await AvatarPhotoCropper.crop(Data([1, 2, 3]), to: CGRect(x: 0, y: 0, width: 1, height: 1))
        }
    }
}
