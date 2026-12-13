//
//  ConsentDocumentReading.swift
//  BelloHub
//

import Foundation
import UniformTypeIdentifiers

/// How the consent sheet turns a file she chose (a PDF scan or a picture of the signed paper) into bytes. The real
/// reader opens the security-scoped URL the file importer returned; a test passes a fake with the bytes in memory.
protocol ConsentDocumentReading: Sendable {
    /// What the file importer offers: PDF files and images.
    var allowedContentTypes: [UTType] { get }

    func readFile(at url: URL) async throws -> ConsentDocumentFile
}
