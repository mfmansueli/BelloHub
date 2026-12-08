//
//  FormLayoutParser.swift
//  BelloHub
//

import CoreGraphics
import Foundation

/// Turns her document, read with where each thing sits, into her form's draft (form import fidelity, C1 to C8), with
/// no model: the deterministic path every iPhone has, and the one the model only ever completes.
///
/// It reads the elements in reading order (`FormLayoutOrder`) and keeps one question open at a time: the lines that
/// continue it (on the next page too), then what answers it (the field of a fillable PDF, the boxes of its options,
/// "Details:", the blank space under it on a flat page). Headings become sections (level 2 when smaller than the first
/// level, or a table's intro); a block for the professional stays hers (C6); a declaration and a signature line become
/// a signature step (C5); a request for photos becomes a photo request (C4). Nothing the document asks is dropped:
/// what it cannot be sure of is kept and flagged for review (C7). Every word is the document's (C2). Pure.
struct FormLayoutParser {
    /// What came out of the last thing emitted, for the date beside a signature.
    enum Emitted: Equatable {
        case nothing
        case initials
        case signature
        case other
    }

    var draft = FormImportDraft.empty
    var pending: FormLayoutPending?
    let body: Double
    let bodyIsBold: Bool
    let titleSize: Double
    let language: String
    let pageHeights: [CGFloat]
    /// Read by Vision: sizes are line heights, and vary more.
    let isRecognized: Bool
    var levelOneSize: Double?
    var inPDFBlock = false
    var inProfessionalBlock = false
    var gridColumns: [String]?
    /// A declaration waiting for its signature line.
    var declaration: FormLayoutPending?
    var lastEmitted = Emitted.nothing
    /// What the document's instructions said about answering ("mark all the regions", "* required").
    var cues = FormLayoutCues()
    /// The table's header said "one answer per row".
    var rowsTakeOne = false
    /// The header line the table's options came from, for the review's source.
    var gridSource: String?
    /// The line read just before, for a table's header over its rows.
    var previousLine: (line: FormLayout.Line, index: Int)?
    /// The heading (or title) just emitted, which a wrapped line in lowercase goes on.
    var headingTail: HeadingTail?
    /// The line whose heading set the first level's size.
    var levelOneLine: Int?

    /// A table's header row: its cells over the boxes, the words before them, and the line itself.
    struct TableHeader {
        var columns: [String]
        var lead: String
        var line: FormLayout.Line
    }

    /// The end of the last heading, for its wrapped second line ("Ficha de microagulhamento" / "convencional").
    struct HeadingTail {
        var fontSize: Double
        var bottom: CGFloat
        var page: Int
        var isTitle: Bool
        var text: String
    }

    /// The draft of a document read with its layout.
    static func draft(from layout: FormLayout) -> FormImportDraft {
        let ordered = FormLayoutOrder.elements(of: layout)
        var parser = FormLayoutParser(layout: layout)
        for (index, text) in ordered.furniture.enumerated() {
            parser.leaveOut(text, index: furnitureLine + index, reason: .pageFurniture)
        }
        for (index, element) in ordered.elements.enumerated() {
            parser.read(element, index: index + 1)
        }
        parser.finish()
        return parser.draft
    }

    /// Left-out furniture is numbered after every line, so its ids never meet a line's.
    static let furnitureLine = 100_000

    init(layout: FormLayout) {
        body = FormLayoutLines.bodySize(of: layout)
        let lines = layout.pages.flatMap(\.lines)
        let boldShare = lines.filter(\.isBold).map(\.text.count).reduce(0, +)
        bodyIsBold = boldShare * 2 > lines.map(\.text.count).reduce(0, +)
        titleSize = layout.pages.first?.lines.map(\.fontSize).max() ?? body
        language = FormImportVocabulary.language(of: lines.map(\.text).joined(separator: " "))
        pageHeights = layout.pages.map(\.size.height)
        isRecognized = layout.source == .recognized
    }

    func isHeading(_ line: FormLayout.Line) -> Bool {
        FormLayoutLines.isHeading(line, body: body, bodyIsBold: bodyIsBold, isRecognized: isRecognized)
    }

    // MARK: - Elements

    mutating func read(_ element: FormLayoutOrder.Element, index: Int) {
        noteGap(before: element)
        switch element.content {
        case .line(let line):
            read(line, element: element, index: index)
        case .field(let widget):
            read(widget, element: element, index: index)
        case .options:
            readOptions(element, index: index)
        }
    }

    /// The empty space under the open question, measured once, at the next thing on the page.
    private mutating func noteGap(before element: FormLayoutOrder.Element) {
        guard var open = pending, open.gapBelow == nil else { return }
        if element.page == open.lastPage {
            open.gapBelow = element.frame.minY - open.lastFrame.maxY
        } else {
            open.gapBelow = pageBottom(open.lastPage) - open.lastFrame.maxY
            open.gapReachesPageEnd = true
        }
        pending = open
    }

    func pageBottom(_ page: Int) -> CGFloat {
        (pageHeights.indices.contains(page) ? pageHeights[page] : 842) * 0.93
    }

    private mutating func read(_ widget: FormLayout.Widget, element: FormLayoutOrder.Element, index: Int) {
        switch widget.kind {
        case .text:
            guard var open = pending else { return }
            if Self.isDetailsField(widget.name) || (!open.options.isEmpty && widget.frame.height < 24) {
                open.asksDetails = true
            } else if open.fields.isEmpty, open.options.isEmpty {
                open.fields.append(widget)
            }
            // Any other field answers nothing she asks (a PDF reader's summary box): nothing to keep.
            pending = open
        case .signature:
            readSignatureField(element: element, index: index)
        case .choice:
            guard var open = pending, open.isOpen else { return }
            open.options = widget.choices
            open.isRadio = true
            pending = open
        case .checkbox, .radio:
            break
        }
    }

    private static func isDetailsField(_ name: String) -> Bool {
        let words = FormLayoutText.words(of: name.replacingOccurrences(of: "_", with: " "))
        return words.contains { FormImportVocabulary.details.contains($0) || $0 == "obs" || $0 == "notes" }
    }

    /// A signature field: the label beside it ("Signature:") became the open label; with none, the declaration (or
    /// the field's own name) is what she signs.
    private mutating func readSignatureField(element: FormLayoutOrder.Element, index: Int) {
        if var open = pending, open.role == .label {
            open.fields.append(FormLayout.Widget(kind: .signature, name: "", frame: element.frame))
            pending = open
            return
        }
        flush()
        let text = declaration?.text ?? ""
        let start = FormLayoutPending(
            role: .label, text: text, line: index, page: element.page, frame: element.frame, fontSize: body
        )
        emitSignature(text: text, from: declaration ?? start, isUnclear: text.isEmpty)
    }

    private mutating func readOptions(_ element: FormLayoutOrder.Element, index: Int) {
        guard case let .options(lead, words, isRadio, group) = element.content else { return }
        if !lead.isEmpty {
            startRow(lead: lead, options: words, element: element, index: index, fontSize: body)
            pending?.isRadio = isRadio
            pending?.group = group
            return
        }
        guard var open = pending, open.fields.isEmpty, open.role != .paragraph,
              open.group == nil || open.group == group else {
            // Options with no question above them: kept, for her to check.
            flush()
            var orphan = FormLayoutPending(
                role: .question, text: "", line: index, page: element.page, frame: element.frame, fontSize: body
            )
            orphan.addOptions(words, frame: element.frame, page: element.page)
            orphan.isRadio = isRadio
            orphan.group = group
            pending = orphan
            return
        }
        open.addOptions(words, frame: element.frame, page: element.page)
        open.isRadio = open.isRadio || isRadio
        open.group = group
        pending = open
    }

    // MARK: - Finishing

    mutating func finish() {
        if var open = pending, open.gapBelow == nil {
            open.gapBelow = pageBottom(open.lastPage) - open.lastFrame.maxY
            open.gapReachesPageEnd = true
            pending = open
        }
        flush()
        if let held = declaration {
            emitSignature(text: held.text, from: held, isUnclear: false)
        }
        // A heading with nothing after it ("AMOSTRA SINTÉTICA PARA TESTE" at the end of a Word file) heads nothing.
        while let last = draft.questions.last, last.question.kind == .section {
            draft.questions.removeLast()
            leaveOut(last.source, index: last.line, reason: .pageFurniture)
        }
    }
}
