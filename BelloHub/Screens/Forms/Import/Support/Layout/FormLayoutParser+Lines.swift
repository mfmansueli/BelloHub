//
//  FormLayoutParser+Lines.swift
//  BelloHub
//

import CoreGraphics
import Foundation

/// How the parser reads one line: what it is decided in this order, the first that fits wins.
extension FormLayoutParser {
    mutating func read(_ line: FormLayout.Line, element: FormLayoutOrder.Element, index: Int) {
        readLine(line, element: element, index: index)
        // The open question took this line (it starts or ends on it): it is as sure as its least sure line.
        if var open = pending, open.lastFrame == element.frame || open.firstFrame == element.frame {
            open.confidence = min(open.confidence, line.confidence)
            pending = open
        }
    }

    private mutating func readLine(_ line: FormLayout.Line, element: FormLayoutOrder.Element, index: Int) {
        let text = FormLayoutText.withoutBlanks(line.text)
        if text.isEmpty || FormLayoutText.isBlankLine(line.text) {
            pending?.blankLines += 1
            return
        }
        if leavesOutForPDF(line, text: text, index: index) { return }
        if takesTitle(line, text: text, element: element) { return }
        if var open = pending, open.role != .paragraph, FormLayoutLines.isDetailsLabel(text) {
            open.asksDetails = true
            pending = open
            return
        }
        if readBoxed(text, line: line, element: element, index: index) { return }
        if readAnswerRow(line, element: element) { return }
        if FormLayoutLines.startsProfessionalBlock(text) {
            startProfessional(line, text: text, element: element, index: index)
            return
        }
        if isHeading(line) {
            flush()
            emitSection(text, fontSize: line.fontSize, element: element, index: index)
            return
        }
        if continues(line, text: text, element: element) {
            pending?.extend(with: text, frame: element.frame, page: element.page)
            return
        }
        flush()
        start(text, fontSize: line.fontSize, element: element, index: index)
    }

    // MARK: - Pieces

    /// Words only a PDF reader needs ("Save the file"), and the block a PDF reader fills ("Automatic summary") up to
    /// the next heading: left out (C2).
    private mutating func leavesOutForPDF(_ line: FormLayout.Line, text: String, index: Int) -> Bool {
        if inPDFBlock {
            guard isHeading(line), !FormLayoutLines.startsPDFBlock(text) else {
                leaveOut(text, index: index, reason: .pdfInstruction)
                return true
            }
            inPDFBlock = false
        }
        guard FormLayoutLines.isPDFInstruction(text) else { return false }
        flush()
        inPDFBlock = FormLayoutLines.startsPDFBlock(text)
        leaveOut(text, index: index, reason: .pdfInstruction)
        return true
    }

    /// The first line of the first page, in its biggest letters (or in capitals, on a page of one size: a typed
    /// form), before anything else.
    private mutating func takesTitle(_ line: FormLayout.Line, text: String, element: FormLayoutOrder.Element) -> Bool {
        let stands = line.fontSize > body * 1.05
            || FormLayoutLines.isCapitals(text, words: FormLayoutText.words(of: text))
        guard draft.title == nil, draft.questions.isEmpty, pending == nil, declaration == nil, element.page == 0,
              line.fontSize >= titleSize - 0.5, stands, !FormLayoutText.asks(text) else {
            return false
        }
        draft.title = FormLayoutLines.titled(FormLayoutText.unnumbered(text))
        return true
    }

    /// A line with boxes: options under the open question, a grid row, a table row or a question with its options.
    private mutating func readBoxed(
        _ text: String, line: FormLayout.Line, element: FormLayoutOrder.Element, index: Int
    ) -> Bool {
        guard let boxed = FormLayoutLines.boxed(text) else { return false }
        let options = boxed.options.filter { !$0.isEmpty }
        if boxed.lead.isEmpty {
            guard !options.isEmpty else { return true }
            if var open = pending, open.fields.isEmpty, open.role != .paragraph {
                open.addOptions(options, frame: element.frame, page: element.page)
                open.asksDetails = open.asksDetails || boxed.asksDetails
                pending = open
            } else {
                flush()
                var orphan = FormLayoutPending(
                    role: .question, text: "", line: index, page: element.page, frame: element.frame,
                    fontSize: line.fontSize
                )
                orphan.addOptions(options, frame: element.frame, page: element.page)
                pending = orphan
            }
            return true
        }
        if options.isEmpty {
            readGridRow(boxed.lead, boxes: FormLayoutText.boxCount(text), line: line, element: element, index: index)
            return true
        }
        if let open = pending, open.isOpen, open.role != .paragraph, open.answerLines < 1.6,
           FormLayoutText.numbered(boxed.lead) == nil, !FormLayoutText.asks(boxed.lead) {
            pending = nil
            emitSection(open.text, fontSize: 0, element: element, index: open.line, level: 2)
        }
        startRow(lead: boxed.lead, options: options, element: element, index: index, fontSize: line.fontSize)
        pending?.asksDetails = boxed.asksDetails
        return true
    }

    /// "Uso protector solar ☐ ☐ ☐" under the columns' headings: one question per row, the headings its options.
    private mutating func readGridRow(
        _ lead: String, boxes: Int, line: FormLayout.Line, element: FormLayoutOrder.Element, index: Int
    ) {
        if gridColumns?.count != boxes, let open = pending, open.options.count == boxes {
            pending = nil
            emitSection(open.text, fontSize: 0, element: element, index: open.line, level: 2)
            gridColumns = open.options
        }
        flush()
        start(lead, fontSize: line.fontSize, element: element, index: index)
        if let columns = gridColumns, columns.count == boxes {
            pending?.options = columns
        }
    }

    /// A table row ("Diabetes ☐ Yes ☐ No") or a question with its boxes on its own line.
    mutating func startRow(
        lead: String, options: [String], element: FormLayoutOrder.Element, index: Int, fontSize: Double
    ) {
        flush()
        gridColumns = nil
        start(lead, fontSize: fontSize, element: element, index: index)
        pending?.role = .question
        pending?.addOptions(options, frame: element.frame, page: element.page)
    }

    /// Answers on the line right under the open question, without boxes: a scale ("0 1 2 … 10") or short words
    /// apart ("Dry      Oily").
    private mutating func readAnswerRow(_ line: FormLayout.Line, element: FormLayoutOrder.Element) -> Bool {
        guard var open = pending, open.fields.isEmpty, open.role == .question || open.role == .label,
              open.answerLines < 1.6, !FormLayoutText.asks(line.text) else { return false }
        guard let answers = FormLayoutLines.scaleRow(line) ?? FormLayoutLines.plainOptions(line) else { return false }
        open.addOptions(answers, frame: element.frame, page: element.page)
        pending = open
        return true
    }

    private mutating func startProfessional(
        _ line: FormLayout.Line, text: String, element: FormLayoutOrder.Element, index: Int
    ) {
        flush()
        if isHeading(line) {
            emitSection(text, fontSize: line.fontSize, element: element, index: index, isForProfessional: true)
            inProfessionalBlock = true
            return
        }
        var block = FormLayoutPending(
            role: .professional, text: text, line: index, page: element.page, frame: element.frame,
            fontSize: line.fontSize
        )
        block.isForProfessional = true
        pending = block
    }

    /// The line goes on with the open question or paragraph: close under it in the same size, or after a line that
    /// did not end its sentence (on the next page too), or starting in lowercase.
    private func continues(_ line: FormLayout.Line, text: String, element: FormLayoutOrder.Element) -> Bool {
        guard let open = pending, open.isOpen, !(open.role == .label && open.text.hasSuffix(":")),
              FormLayoutText.numbered(text) == nil,
              !(text.hasSuffix(":") && FormLayoutText.words(of: text).count <= 5 && text.first?.isUppercase == true),
              abs(line.fontSize - open.fontSize) <= max(1, open.fontSize * (isRecognized ? 0.35 : 0.12)) else {
            return false
        }
        let previous = open.lines.last ?? ""
        let endsOpen = !(previous.last.map { ".?:!؟？".contains($0) } ?? true)
        let startsLower = text.first?.isLowercase == true
        guard element.page == open.lastPage else { return endsOpen || startsLower }
        // On the same page a sentence goes on in lowercase, or in the tight spacing of one paragraph.
        let gap = element.frame.minY - open.lastFrame.maxY
        guard gap < open.fontSize * 1.2 else { return false }
        return gap < open.fontSize * 0.7 || startsLower
    }

    /// A new question, label or paragraph, by its words.
    private mutating func start(_ text: String, fontSize: Double, element: FormLayoutOrder.Element, index: Int) {
        let words = FormLayoutText.words(of: text)
        let role: FormLayoutPending.Role
        if FormLayoutText.numbered(text) != nil || FormLayoutText.asks(text)
            || FormLayoutLines.inlineOptions(text) != nil {
            role = .question
        } else if text.hasSuffix(":") && words.count <= 8 {
            role = .label
        } else if words.count <= 6 && !text.hasSuffix(".") {
            role = .question
        } else {
            role = .paragraph
        }
        var next = FormLayoutPending(
            role: role, text: text, line: index, page: element.page, frame: element.frame, fontSize: fontSize
        )
        next.isForProfessional = inProfessionalBlock
        pending = next
    }

    mutating func leaveOut(_ text: String, index: Int, reason: FormImportLeftOut.Reason) {
        draft.leftOut.append(FormImportLeftOut(line: index, text: text, reason: reason))
    }
}
