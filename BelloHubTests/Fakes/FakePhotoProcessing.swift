//
//  FakePhotoProcessing.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// Photo processing that returns the source as both sizes, or throws.
struct FakePhotoProcessing: PhotoProcessing {
    var fails = false
    /// Put before the full image's bytes, so a test can tell which pipeline a photo went through.
    var marker = Data()
    /// What every picture says of when it was taken.
    var takenDate: Date?

    func process(_ source: Data) async throws -> PhotoData {
        if fails { throw PhotoProcessingError.unreadable }
        return PhotoData(image: marker + source, thumbnail: source)
    }

    func takenDate(of source: Data) -> Date? { takenDate }
}
