//
//  SystemConsentDocumentRenderer.swift
//  BelloHub
//

import Foundation
import ImageIO
import PDFKit
import UIKit
import UniformTypeIdentifiers

/// Draws a PDF's pages with PDFKit (white paper under the ink, as printed) and a picture with ImageIO (turned the
/// right way up), each to `ConsentPageRules.pixelSize`, and saves each as a JPEG at the first quality that fits
/// `ConsentPageRules.maxBytes`. A JPEG made from pixels carries no metadata: no place, no camera, no date.
struct SystemConsentDocumentRenderer: ConsentDocumentRendering {
    func render(_ file: ConsentDocumentFile) async throws(ConsentRenderError) -> ConsentDocumentRender {
        let result = await Task.detached(priority: .userInitiated) { Self.draw(file) }.value
        return try result.get()
    }

    private static func draw(_ file: ConsentDocumentFile) -> Result<ConsentDocumentRender, ConsentRenderError> {
        let images: [CGImage]
        if file.contentType.conforms(to: .pdf) {
            guard let document = PDFDocument(data: file.data) else { return .failure(.unreadable) }
            guard ConsentPageRules.accepts(pageCount: document.pageCount) else {
                return .failure(document.pageCount == 0 ? .unreadable : .tooManyPages)
            }
            images = (0..<document.pageCount).compactMap { document.page(at: $0).flatMap(drawn) }
        } else {
            images = picture(file.data).map { [$0] } ?? []
        }
        guard !images.isEmpty else { return .failure(.unreadable) }
        var pages: [ConsentAttachmentPage] = []
        var kept: [ConsentPageImage] = []
        for image in images {
            guard let data = jpeg(image) else { return .failure(.unreadable) }
            let page = ConsentPageImage(data: data)
            pages.append(ConsentAttachmentPage(
                sha256: page.sha256, width: image.width, height: image.height, byteCount: data.count
            ))
            kept.append(page)
        }
        return .success(ConsentDocumentRender(
            attachment: ConsentAttachment(fileName: file.fileName, pages: pages), images: kept
        ))
    }

    private static func drawn(_ page: PDFPage) -> CGImage? {
        let box = page.bounds(for: .mediaBox)
        let rotated = page.rotation % 180 == 0 ? box.size : CGSize(width: box.height, height: box.width)
        let size = ConsentPageRules.pixelSize(for: rotated)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let image = UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            let cg = context.cgContext
            cg.translateBy(x: 0, y: size.height)
            cg.scaleBy(x: size.width / rotated.width, y: -size.height / rotated.height)
            page.draw(with: .mediaBox, to: cg)
        }
        return image.cgImage
    }

    private static func picture(_ data: Data) -> CGImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = properties[kCGImagePropertyPixelWidth] as? CGFloat,
              let height = properties[kCGImagePropertyPixelHeight] as? CGFloat
        else { return nil }
        let size = ConsentPageRules.pixelSize(for: CGSize(width: width, height: height))
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: max(size.width, size.height)
        ]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }

    private static func jpeg(_ image: CGImage) -> Data? {
        for quality in ConsentPageRules.qualities {
            let data = NSMutableData()
            guard let destination = CGImageDestinationCreateWithData(data, UTType.jpeg.identifier as CFString, 1, nil)
            else { return nil }
            CGImageDestinationAddImage(
                destination, image, [kCGImageDestinationLossyCompressionQuality: quality] as CFDictionary
            )
            guard CGImageDestinationFinalize(destination) else { return nil }
            if data.length <= ConsentPageRules.maxBytes { return data as Data }
        }
        return nil
    }
}
