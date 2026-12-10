//
//  FormTextReader.swift
//  BelloHub
//

import PDFKit
import UIKit
import UniformTypeIdentifiers
import Vision

/// The real reader (D189; form import fidelity C8): for a PDF, each page's fields and text layer with their positions
/// (`PDFLayoutExtractor`), and Vision on the page's picture when it has no text layer that decodes; Vision on each
/// picture or scanned page (`VisionLayoutReader`); for Word, WebKit shows the document, `WordDocumentRenderer` turns
/// it into a PDF in memory and that is read like any PDF. Says how far it is after every page (C10) and stops between
/// pages when its task is cancelled. The file is opened for the read only (security-scoped access is closed right
/// after) and nothing is written anywhere.
@MainActor
final class FormTextReader: FormTextReading {
    /// A form is a few pages; a bigger file is refused before it is read.
    nonisolated static let maximumBytes = 25 * 1024 * 1024
    /// More pages than this are not read: a long anamnesis is 10 to 20 pages (the owner's is 13; was 10).
    nonisolated static let maximumPages = 40
    /// A picture's page, in points, when it has none of its own: A4.
    nonisolated static let picturePage = CGSize(width: 595, height: 842)

    private let wordRenderer: WordDocumentRenderer
    private let vision: VisionLayoutReader
    private let files: any CoordinatedFileReading

    init(
        wordRenderer: WordDocumentRenderer = WordDocumentRenderer(),
        vision: VisionLayoutReader = VisionLayoutReader(),
        files: any CoordinatedFileReading = CoordinatedFileReader()
    ) {
        self.wordRenderer = wordRenderer
        self.vision = vision
        self.files = files
    }

    var allowedContentTypes: [UTType] { Self.contentTypes }

    /// PDF, pictures and Word: what the file importer offers, here and in the pickers of the paper door.
    nonisolated static var contentTypes: [UTType] { [.pdf, .image] + wordTypes }

    /// .docx, .doc and .rtf: what Word and Pages export and what WhatsApp passes on.
    nonisolated static let wordTypes: [UTType] = [
        UTType("org.openxmlformats.wordprocessingml.document"), UTType("com.microsoft.word.doc"), .rtf
    ].compactMap(\.self)

    func read(
        _ source: FormImportSource, progress: @escaping @MainActor @Sendable (FormImportProgress) -> Void
    ) async throws(FormTextReadError) -> FormReadText {
        switch source {
        case .images(let pictures):
            let chosen = Array(pictures.prefix(Self.maximumPages))
            var pages: [FormLayout.Page] = []
            progress(FormImportProgress(stage: .reading, done: 0, total: chosen.count))
            for (index, picture) in chosen.enumerated() {
                try Self.checkCancellation()
                pages.append(try await vision.page(from: picture, pageSize: Self.size(of: picture)))
                progress(FormImportProgress(stage: .reading, done: index + 1, total: chosen.count))
            }
            let layout = FormLayout(pages: pages, source: .recognized)
            return try Self.nonEmpty(FormReadText(layout: layout, pageCount: pictures.count))
        case .file(let url):
            let (data, type) = try await load(url)
            var text: FormReadText
            if type.conforms(to: .pdf) {
                text = try await Self.read(pdf: data, vision: vision, progress: progress)
            } else if type.conforms(to: .image) {
                progress(FormImportProgress(stage: .reading, done: 0, total: 1))
                let page = try await vision.page(from: data, pageSize: Self.size(of: data))
                progress(FormImportProgress(stage: .reading, done: 1, total: 1))
                text = FormReadText(layout: FormLayout(pages: [page], source: .recognized), pageCount: 1)
            } else if Self.wordTypes.contains(where: { type.conforms(to: $0) }) {
                text = try await readWord(data, type: type, progress: progress)
            } else {
                throw .unsupportedType
            }
            text.fileName = url.lastPathComponent
            text.layout.fileName = url.lastPathComponent
            return try Self.nonEmpty(text)
        }
    }

    // MARK: - Word

    /// A .docx straight from its XML; anything else (or a .docx it cannot open) drawn by WebKit and read as a PDF.
    private func readWord(
        _ data: Data, type: UTType, progress: @escaping @MainActor @Sendable (FormImportProgress) -> Void
    ) async throws(FormTextReadError) -> FormReadText {
        progress(FormImportProgress(stage: .reading, done: 0, total: 1))
        let layout = await Task.detached(priority: .userInitiated) { DocxLayoutReader().layout(of: data) }.value
        if let layout {
            progress(FormImportProgress(stage: .reading, done: 1, total: 1))
            return FormReadText(layout: layout, pageCount: layout.pages.count)
        }
        guard let pdf = await wordRenderer.pdf(from: data, type: type) else { throw .wordUnreadable }
        return try await Self.read(pdf: pdf, vision: vision, progress: progress)
    }

    // MARK: - Files

    /// Through `CoordinatedFileReading`, so a file still in iCloud Drive is downloaded first (forms-flows P0 item 3);
    /// the wait shows as the reading bar's first step.
    private func load(_ url: URL) async throws(FormTextReadError) -> (Data, UTType) {
        do {
            return try await files.read(url) { url in
                let values = try? url.resourceValues(forKeys: [.fileSizeKey, .contentTypeKey])
                if let size = values?.fileSize, size > Self.maximumBytes { throw FormTextReadError.tooLarge }
                let type = values?.contentType ?? UTType(filenameExtension: url.pathExtension) ?? .data
                guard let data = try? Data(contentsOf: url, options: .mappedIfSafe) else {
                    throw FormTextReadError.unreadable
                }
                guard data.count <= Self.maximumBytes else { throw FormTextReadError.tooLarge }
                return (Data(data), type)
            }
        } catch let error as FormTextReadError {
            throw error
        } catch CoordinatedFileError.needsDownload {
            throw .needsInternet
        } catch CoordinatedFileError.notOnThisIPhone {
            throw .notOnThisIPhone
        } catch {
            throw Task.isCancelled ? .cancelled : .unreadable
        }
    }

    private static func nonEmpty(_ text: FormReadText) throws(FormTextReadError) -> FormReadText {
        guard text.lines.contains(where: { $0.contains { $0.isLetter } }) else { throw .noText }
        return text
    }

    private static func checkCancellation() throws(FormTextReadError) {
        if Task.isCancelled { throw .cancelled }
    }

    private static func size(of picture: Data) -> CGSize {
        guard let image = UIImage(data: picture), image.size.width > 0 else { return picturePage }
        // Points of an A4 width, the picture's proportions: the parser's distances stay those of a printed page.
        return CGSize(width: picturePage.width, height: picturePage.width * image.size.height / image.size.width)
    }

    // MARK: - PDF

    /// Each page's fields and text layer; a page with no text that decodes (a scan saved as PDF, a font with no
    /// Unicode map) is drawn and read by Vision. The PDF is opened off the main actor, one page at a time.
    private static func read(
        pdf data: Data, vision: VisionLayoutReader,
        progress: @escaping @MainActor @Sendable (FormImportProgress) -> Void
    ) async throws(FormTextReadError) -> FormReadText {
        let opened = await Task.detached(priority: .userInitiated) { () -> (count: Int, fillable: Bool)? in
            guard let document = PDFDocument(data: data) else { return nil }
            let fillable = (0..<document.pageCount).contains { index in
                document.page(at: index)?.annotations.contains { $0.type == "Widget" } ?? false
            }
            return (document.pageCount, fillable)
        }.value
        guard let opened else { throw .unreadable }
        let count = min(opened.count, maximumPages)
        var pages: [FormLayout.Page] = []
        var recognized = 0
        progress(FormImportProgress(stage: .reading, done: 0, total: count))
        for index in 0..<count {
            try checkCancellation()
            let extracted = await Task.detached(priority: .userInitiated) { () -> ExtractedPage in
                guard let page = PDFDocument(data: data)?.page(at: index) else { return .missing }
                if let layout = PDFLayoutExtractor().page(page), !layout.lines.isEmpty { return .text(layout) }
                return picture(of: page).map { .picture($0, page.bounds(for: .mediaBox).size) } ?? .missing
            }.value
            switch extracted {
            case .text(let layout):
                pages.append(layout)
            case .picture(let picture, let size):
                pages.append(try await vision.page(from: picture, pageSize: size))
                recognized += 1
            case .missing:
                break
            }
            progress(FormImportProgress(stage: .reading, done: index + 1, total: count))
        }
        let source: FormLayout.Source = opened.fillable ? .fillablePDF : recognized == count ? .recognized : .textPDF
        return FormReadText(layout: FormLayout(pages: pages, source: source), pageCount: opened.count)
    }

    /// What one page of a PDF gave: its text layer, or its picture for Vision.
    private enum ExtractedPage: Sendable {
        case text(FormLayout.Page)
        case picture(Data, CGSize)
        case missing
    }

    /// One page drawn at twice its size on white, enough for Vision to read small print.
    nonisolated private static func picture(of page: PDFPage) -> Data? {
        let bounds = page.bounds(for: .mediaBox)
        let size = CGSize(width: bounds.width * 2, height: bounds.height * 2)
        let format = UIGraphicsImageRendererFormat()
        format.opaque = true
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            context.cgContext.translateBy(x: 0, y: size.height)
            context.cgContext.scaleBy(x: 2, y: -2)
            page.draw(with: .mediaBox, to: context.cgContext)
        }
        return image.jpegData(compressionQuality: 0.9)
    }
}
