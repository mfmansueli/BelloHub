//
//  FormLayout.swift
//  BelloHub
//

import CoreGraphics
import Foundation

/// What was read from her document, with where each thing sits (form import fidelity, C8): per page, the lines of text
/// with their frames and the runs a wide gap or a box splits them into, and the fields of a fillable PDF (text,
/// checkbox, radio, signature) with their frames and names. Coordinates are in points from the page's top left, y down,
/// whatever the source (PDFKit or Vision). Pure data: `FormLayoutParser` turns it into sections and questions.
struct FormLayout: Hashable, Sendable {
    enum Source: String, Hashable, Sendable {
        /// A PDF with fields (AcroForm).
        case fillablePDF
        /// A PDF with a text layer and no fields, or a Word file drawn as one.
        case textPDF
        /// Pictures read by Vision: a scan, a photo, a PDF of scanned pages.
        case recognized
    }

    /// A piece of a line on its own: an option after a box, the cell of a table, words after a wide gap.
    struct Run: Hashable, Sendable {
        var text: String
        var frame: CGRect
        /// Vision's confidence in the words, 0...1; 1 for text a PDF or a Word file holds as text.
        var confidence: Double = 1
        /// Vision's other readings of the run, when they differ from `text`: a consent read from paper offers them as
        /// the fixes of the words to check (F5c, D226). Empty for text a PDF or a Word file holds as text.
        var alternatives: [String] = []
    }

    /// Under this, Vision was not sure of a line's words (it says 0.3 or 0.5 for those, 1 for a clear line): the line
    /// is kept as a question to check, and the model may not call it a heading or leave it out (form import fidelity).
    static let lowConfidence = 0.6

    struct Line: Hashable, Sendable {
        var text: String
        var frame: CGRect
        var runs: [Run]
        /// The text's size in points (the line's height for a recognized line).
        var fontSize: Double
        var isBold: Bool

        /// The least sure of its runs.
        var confidence: Double { runs.map(\.confidence).min() ?? 1 }

        init(text: String, frame: CGRect, runs: [Run]? = nil, fontSize: Double? = nil, isBold: Bool = false) {
            self.text = text
            self.frame = frame
            self.runs = runs ?? [Run(text: text, frame: frame)]
            self.fontSize = fontSize ?? Double(frame.height)
            self.isBold = isBold
        }
    }

    enum WidgetKind: String, Hashable, Sendable {
        case text
        case checkbox
        case radio
        case signature
        /// A list or a combo box: its choices are in `Widget.choices`.
        case choice
    }

    struct Widget: Hashable, Sendable {
        var kind: WidgetKind
        var name: String
        var frame: CGRect
        var isMultiline: Bool
        var choices: [String]

        init(kind: WidgetKind, name: String, frame: CGRect, isMultiline: Bool = false, choices: [String] = []) {
            self.kind = kind
            self.name = name
            self.frame = frame
            self.isMultiline = isMultiline
            self.choices = choices
        }
    }

    struct Page: Hashable, Sendable {
        var size: CGSize
        var lines: [Line]
        var widgets: [Widget]

        init(size: CGSize = CGSize(width: 595, height: 842), lines: [Line], widgets: [Widget] = []) {
            self.size = size
            self.lines = lines
            self.widgets = widgets
        }
    }

    var pages: [Page]
    var source: Source
    var fileName: String?

    /// Lines with no position (a scripted reader, an older path): one page, one line under the other.
    init(lines: [String], fileName: String? = nil) {
        let placed = lines.enumerated().map { index, text in
            Line(text: text, frame: CGRect(x: 40, y: 40 + Double(index) * 16, width: 500, height: 11), fontSize: 11)
        }
        self.init(pages: [Page(lines: placed)], source: .textPDF, fileName: fileName)
    }

    init(pages: [Page], source: Source, fileName: String? = nil) {
        self.pages = pages
        self.source = source
        self.fileName = fileName
    }

    /// Every line's words, page after page, in the order they were read.
    var lines: [String] { pages.flatMap { $0.lines.map(\.text) } }
}
