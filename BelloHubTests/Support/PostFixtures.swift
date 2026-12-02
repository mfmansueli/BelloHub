//
//  PostFixtures.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import UIKit

/// Drawn pictures and photos for the post editor's tests.
enum PostFixtures {
    /// A plain picture with a dark square in the middle.
    static func image(width: Int = 300, height: Int = 400) throws -> CGImage {
        let data = jpeg(width: width, height: height)
        guard let image = UIImage(data: data)?.cgImage else { throw PhotoProcessingError.unreadable }
        return image
    }

    static func jpeg(width: Int = 300, height: Int = 400) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let size = CGSize(width: width, height: height)
        return UIGraphicsImageRenderer(size: size, format: format).jpegData(withCompressionQuality: 0.95) { context in
            UIColor(red: 0.85, green: 0.7, blue: 0.6, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            UIColor(red: 0.2, green: 0.1, blue: 0.1, alpha: 1).setFill()
            context.fill(CGRect(x: size.width * 0.4, y: size.height * 0.4, width: size.width * 0.2,
                                height: size.width * 0.2))
        }
    }

    static func photo(
        kind: PhotoKind, day: Int, recordID: UUID? = nil, clientID: UUID = UUID()
    ) -> Photo {
        Photo(
            id: UUID(), clientID: clientID, recordID: recordID,
            takenAt: TestClock.now.addingTimeInterval(Double(day) * 86_400), kind: kind,
            visibility: .professionalOnly
        )
    }
}
