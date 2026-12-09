//
//  ConsentDocumentRendering.swift
//  BelloHub
//

import Foundation

/// Why a document she attached cannot become a consent (D227).
enum ConsentRenderError: Error, Equatable, Sendable {
    /// Not a PDF or a picture the iPhone can draw.
    case unreadable
    /// More pages than `ConsentPageRules.maxPages`.
    case tooManyPages
}

/// Draws a document she chose (a PDF or a picture, `ConsentDocumentReading`) into the pages the client sees: each a
/// JPEG with no metadata, within `ConsentPageRules`. The real renderer uses PDFKit and ImageIO on the iPhone;
/// nothing leaves it. A test passes a fake.
protocol ConsentDocumentRendering: Sendable {
    func render(_ file: ConsentDocumentFile) async throws(ConsentRenderError) -> ConsentDocumentRender
}
