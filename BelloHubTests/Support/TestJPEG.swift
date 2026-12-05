//
//  TestJPEG.swift
//  BelloHubTests
//

import UIKit

/// A plain JPEG drawn in memory, for the photo tests: a square of one color, `width` x `height` px.
enum TestJPEG {
    static func make(width: Int = 400, height: Int = 400, color: UIColor = .systemTeal) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let size = CGSize(width: width, height: height)
        return UIGraphicsImageRenderer(size: size, format: format).jpegData(withCompressionQuality: 0.8) { context in
            color.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }

    /// The same picture as PNG bytes: a real image that is not a JPEG.
    static func png(side: Int = 400) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let size = CGSize(width: side, height: side)
        return UIGraphicsImageRenderer(size: size, format: format).pngData { context in
            UIColor.systemPink.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }
}
