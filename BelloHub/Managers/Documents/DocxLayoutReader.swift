//
//  DocxLayoutReader.swift
//  BelloHub
//

import CoreGraphics
import Foundation

/// A Word file (.docx) read straight from its XML (form import fidelity, C8): every paragraph a line with its size and
/// weight, every table row a line with one run per cell. Works where WebKit cannot draw the file (the simulator, a
/// file WebKit shows as raw text), with nothing written anywhere: the zip is opened in memory. Nil when the file is not
/// a .docx it can read, so the caller falls back to WebKit.
nonisolated struct DocxLayoutReader {
    /// Points between two lines, under the line's own height.
    static let lineGap: CGFloat = 6
    static let page = CGSize(width: 595, height: 842)
    static let margin: CGFloat = 56

    func layout(of data: Data) -> FormLayout? {
        guard let xml = DocxArchive(data: data)?.file(named: "word/document.xml") else { return nil }
        let collector = DocxParagraphCollector()
        let parser = XMLParser(data: xml)
        parser.delegate = collector
        guard parser.parse(), collector.paragraphs.contains(where: { !$0.text.isEmpty }) else { return nil }
        return FormLayout(pages: pages(of: collector.paragraphs), source: .textPDF)
    }

    /// Paragraphs placed one under the other, a new page when the page is full.
    private func pages(of paragraphs: [DocxParagraphCollector.Paragraph]) -> [FormLayout.Page] {
        var pages: [FormLayout.Page] = []
        var lines: [FormLayout.Line] = []
        var top = Self.margin
        let width = Self.page.width - 2 * Self.margin
        for paragraph in paragraphs {
            let height = CGFloat(paragraph.size) * 1.2
            if top + height > Self.page.height - Self.margin {
                pages.append(FormLayout.Page(size: Self.page, lines: lines))
                lines = []
                top = Self.margin
            }
            guard !paragraph.text.isEmpty else {
                top += height + Self.lineGap
                continue
            }
            let cellWidth = width / CGFloat(max(paragraph.cells.count, 1))
            let runs = paragraph.cells.enumerated().compactMap { index, cell -> FormLayout.Run? in
                guard !cell.isEmpty else { return nil }
                let frame = CGRect(x: Self.margin + CGFloat(index) * cellWidth, y: top,
                                   width: cellWidth * 0.9, height: height)
                return FormLayout.Run(text: cell, frame: frame)
            }
            let frame = CGRect(x: Self.margin, y: top, width: width, height: height)
            lines.append(FormLayout.Line(
                text: paragraph.text, frame: frame, runs: runs, fontSize: paragraph.size, isBold: paragraph.isBold
            ))
            top += height + Self.lineGap + CGFloat(paragraph.spacingAfter)
        }
        pages.append(FormLayout.Page(size: Self.page, lines: lines))
        return pages
    }
}
