//
//  FakeConsentDocumentRenderer.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// Draws any file into `pageCount` tiny "JPEGs" (each different), or fails as asked.
struct FakeConsentDocumentRenderer: ConsentDocumentRendering {
    var pageCount = 2
    var failure: ConsentRenderError?

    func render(_ file: ConsentDocumentFile) async throws(ConsentRenderError) -> ConsentDocumentRender {
        if let failure { throw failure }
        let images = (0..<pageCount).map { ConsentPageImage(data: Data([0xFF, 0xD8, UInt8($0), 0xFF, 0xD9])) }
        let pages = images.map {
            ConsentAttachmentPage(sha256: $0.sha256, width: 1131, height: 1600, byteCount: $0.data.count)
        }
        let attachment = ConsentAttachment(fileName: file.fileName, pages: pages)
        return ConsentDocumentRender(attachment: attachment, images: images)
    }
}
