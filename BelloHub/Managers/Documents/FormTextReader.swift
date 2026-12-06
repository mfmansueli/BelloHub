//
//  FormTextReader.swift
//  BelloHub
//

import PDFKit
import UIKit
import UniformTypeIdentifiers
import Vision

/// The real reader (D189): Vision's text recognition on each picture or scanned page, PDFKit for a PDF's own text
/// (a scanned PDF with no text layer is drawn page by page and read with Vision), and for Word WebKit shows the
/// document, `WordDocumentRenderer` turns it into a PDF in memory and PDFKit reads that. The file is opened for the
/// read only (security-scoped access is closed right after) and nothing is written anywhere.
@MainActor
final class FormTextReader: FormTextReading {
    /// A form is a few pages; a bigger file is refused before it is read.
    nonisolated static let maximumBytes = 25 * 1024 * 1024
    /// More pages than this are not read.
    nonisolated static let maximumPages = 10

    private let wordRenderer: WordDocumentRenderer

    init(wordRenderer: WordDocumentRenderer = WordDocumentRenderer()) {
        self.wordRenderer = wordRenderer
    }

    var allowedContentTypes: [UTType] {
        [.pdf, .image] + Self.wordTypes
    }

    /// .docx, .doc and .rtf: what Word and Pages export and what WhatsApp passes on.
    nonisolated static let wordTypes: [UTType] = [
        UTType("org.openxmlformats.wordprocessingml.document"), UTType("com.microsoft.word.doc"), .rtf
    ].compactMap(\.self)

    func read(_ source: FormImportSource) async throws(FormTextReadError) -> FormReadText {
        switch source {
        case .images(let pages):
            var lines: [String] = []
            for page in pages.prefix(Self.maximumPages) {
                lines += try await Self.recognizedLines(in: page)
            }
            return try Self.nonEmpty(FormReadText(lines: lines, pageCount: pages.count, fileName: nil))
        case .file(let url):
            let (data, type) = try await Self.load(url)
            let text: FormReadText
            if type.conforms(to: .pdf) {
                text = try await Self.read(pdf: data)
            } else if type.conforms(to: .image) {
                text = FormReadText(lines: try await Self.recognizedLines(in: data), pageCount: 1)
            } else if Self.wordTypes.contains(where: { type.conforms(to: $0) }) {
                guard let pdf = await wordRenderer.pdf(from: data, type: type) else { throw .wordUnreadable }
                text = try await Self.read(pdf: pdf)
            } else {
                throw .unsupportedType
            }
            var named = text
            named.fileName = url.lastPathComponent
            return try Self.nonEmpty(named)
        }
    }

    // MARK: - Files

    private static func load(_ url: URL) async throws(FormTextReadError) -> (Data, UTType) {
        let result = await Task.detached(priority: .userInitiated) { () -> Result<(Data, UTType), FormTextReadError> in
            let isScoped = url.startAccessingSecurityScopedResource()
            defer { if isScoped { url.stopAccessingSecurityScopedResource() } }
            let values = try? url.resourceValues(forKeys: [.fileSizeKey, .contentTypeKey])
            if let size = values?.fileSize, size > maximumBytes { return .failure(.tooLarge) }
            let type = values?.contentType ?? UTType(filenameExtension: url.pathExtension) ?? .data
            guard let data = try? Data(contentsOf: url, options: .mappedIfSafe) else { return .failure(.unreadable) }
            guard data.count <= maximumBytes else { return .failure(.tooLarge) }
            return .success((Data(data), type))
        }.value
        return try result.get()
    }

    private static func nonEmpty(_ text: FormReadText) throws(FormTextReadError) -> FormReadText {
        guard text.lines.contains(where: { $0.contains { $0.isLetter } }) else { throw .noText }
        return text
    }

    // MARK: - PDF

    /// The PDF's own text, page by page; a page with no text layer (a scan saved as PDF) is drawn and read by Vision.
    private static func read(pdf data: Data) async throws(FormTextReadError) -> FormReadText {
        guard let document = PDFDocument(data: data) else { throw .unreadable }
        var lines: [String] = []
        let count = min(document.pageCount, maximumPages)
        for index in 0..<count {
            guard let page = document.page(at: index) else { continue }
            let text = page.string?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if text.contains(where: \.isLetter) {
                lines += text.components(separatedBy: .newlines)
            } else if let image = picture(of: page) {
                lines += try await recognizedLines(in: image)
            }
        }
        return FormReadText(lines: lines, pageCount: document.pageCount)
    }

    /// One page drawn at twice its size, enough for Vision to read small print.
    private static func picture(of page: PDFPage) -> Data? {
        let bounds = page.bounds(for: .mediaBox)
        let size = CGSize(width: bounds.width * 2, height: bounds.height * 2)
        let image = page.thumbnail(of: size, for: .mediaBox)
        return image.jpegData(compressionQuality: 0.9)
    }

    // MARK: - Vision

    /// The lines Vision reads on a picture, top to bottom and in reading order across a line, in whatever language
    /// the paper is written (automatic language detection).
    private static func recognizedLines(in image: Data) async throws(FormTextReadError) -> [String] {
        var request = RecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        request.automaticallyDetectsLanguage = true
        let observations: [RecognizedTextObservation]
        do {
            observations = try await request.perform(on: image)
        } catch {
            throw .unreadable
        }
        return observations
            .sorted { lhs, rhs in
                // Vision's origin is the bottom left: a higher line has a larger y.
                let left = lhs.boundingBox.cgRect
                let right = rhs.boundingBox.cgRect
                if abs(left.midY - right.midY) > min(left.height, right.height) / 2 { return left.midY > right.midY }
                return left.minX < right.minX
            }
            .compactMap { $0.topCandidates(1).first?.string }
    }
}
