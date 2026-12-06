//
//  PaperDocumentPreparer.swift
//  BelloHub
//

import Foundation
import UniformTypeIdentifiers

/// Turns what she gave a paper sheet (a photo, a file, a scan) into the sealed `ConsentDocument` the vault keeps. One
/// owner for the signed paper (D55) and for a file she keeps for a client (D188 H2.5): a photo goes through the photo
/// pipeline (no more than 2048 px, no metadata), a PDF is kept as it is, a scan of several pages becomes one PDF.
/// Nothing reaches a log, the network or the photo library.
struct PaperDocumentPreparer: Sendable {
    let photos: any PhotoProcessing
    let files: any ConsentDocumentReading
    let combiner: any ScannedPagesCombining

    var allowedFileTypes: [UTType] { files.allowedContentTypes }

    /// A picture she took or picked.
    func photo(_ source: Data, fileName: String? = nil) async throws -> ConsentDocument {
        let prepared = try await photos.process(source)
        return ConsentDocument(
            kind: .photo, fileName: fileName, contentType: UTType.jpeg.identifier, data: prepared.image,
            thumbnail: prepared.thumbnail
        )
    }

    /// A file she chose. A picture chosen as a file is prepared as a photo; a PDF is kept as it is, up to the limit.
    func file(at url: URL) async throws -> ConsentDocument {
        let file = try await files.readFile(at: url)
        if file.contentType.conforms(to: .image) { return try await photo(file.data, fileName: file.fileName) }
        guard ConsentRecordRules.acceptsDocument(bytes: file.data.count) else { throw ConsentDocumentError.tooLarge }
        return ConsentDocument(
            kind: .file, fileName: file.fileName, contentType: file.contentType.identifier, data: file.data,
            thumbnail: nil
        )
    }

    /// A scan (CLI-15): one page is kept as a photo, several as one PDF, each page prepared like a photo first.
    func scan(_ pages: [Data]) async throws -> ConsentDocument {
        if pages.count == 1 { return try await photo(pages[0]) }
        var prepared: [Data] = []
        for page in pages { prepared.append(try await photos.process(page).image) }
        let pdf = try await combiner.pdf(from: prepared)
        guard ConsentRecordRules.acceptsDocument(bytes: pdf.count) else { throw ConsentDocumentError.tooLarge }
        return ConsentDocument(
            kind: .file, fileName: "scan.pdf", contentType: UTType.pdf.identifier, data: pdf, thumbnail: nil
        )
    }
}
