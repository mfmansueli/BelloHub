//
//  PDFScannedPagesCombiner.swift
//  BelloHub
//

import UIKit

/// One PDF page per scanned image, each page the size of its image, drawn in memory (no file is written).
struct PDFScannedPagesCombiner: ScannedPagesCombining {
    enum CombineError: Error {
        case unreadablePage
    }

    func pdf(from pages: [Data]) async throws -> Data {
        let images = try pages.map { data in
            guard let image = UIImage(data: data) else { throw CombineError.unreadablePage }
            return image
        }
        let first = images.first.map { CGRect(origin: .zero, size: $0.size) } ?? .zero
        let renderer = UIGraphicsPDFRenderer(bounds: first)
        return renderer.pdfData { context in
            for image in images {
                let bounds = CGRect(origin: .zero, size: image.size)
                context.beginPage(withBounds: bounds, pageInfo: [:])
                image.draw(in: bounds)
            }
        }
    }
}
