//
//  FormTextReading.swift
//  BelloHub
//

import UniformTypeIdentifiers

/// Reads the text of her own form on the iPhone (D189, plan section F3): Vision for photos and scans, PDFKit for a PDF,
/// and WebKit then PDFKit for a Word file, with where each line and field sits (form import fidelity, C8). Works on
/// every iPhone with iOS 26, with or without Apple Intelligence. Nothing is uploaded and nothing is written to disk:
/// the picture or file is read in memory and let go (docs/06-PRIVACY-SECURITY.md). A test or a UI test passes a
/// scripted reader.
@MainActor
protocol FormTextReading {
    /// What the file importer offers: PDF, Word and pictures.
    var allowedContentTypes: [UTType] { get }

    /// Reads the document, saying after each page how far it is (C10). Throws `.cancelled` when its task is cancelled.
    func read(
        _ source: FormImportSource, progress: @escaping @MainActor @Sendable (FormImportProgress) -> Void
    ) async throws(FormTextReadError) -> FormReadText
}

extension FormTextReading {
    /// A read nobody watches.
    func read(_ source: FormImportSource) async throws(FormTextReadError) -> FormReadText {
        try await read(source) { _ in }
    }
}
