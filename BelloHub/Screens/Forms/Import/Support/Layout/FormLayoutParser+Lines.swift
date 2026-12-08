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
        previousLine = (line, index)
        // The open question took this line (it starts or ends on it): it is as sure as its least sure line.
        if var open = pending, open.lastFrame == element.frame || open.firstFrame == element.frame {
            open.confidence = min(open.confidence, line.confidence)
            pending = open
        }
    }

    private mutating func readLine(_ line: FormLayout.Line, element: FormLayoutOrder.Element, index: Int) {
        let read = isRecognized ? FormLayoutText.withRecognizedBoxes(line.text) : line.text
        let text = FormLayoutText.withoutBlanks(read)
        if text.isEmpty || FormLayoutText.isBlankLine(read) {
            pending?.blankLines += 1
            return
        }
        if leavesOutForPDF(line, text: text, index: index) || takesTitle(line, text: text, element: element) { return }
        if extendsHeading(line, text: text, element: element) { return }
        if var open = pending, open.role != .paragraph, FormLayoutLines.isDetailsLabel(text) {
            open.asksDetails = true
            pending = open
            return
        }
        if readBoxed(text, line: line, element: element, index: index) || readAnswerRow(line, element: element) {
            return
        }
        if FormLayoutLines.startsProfessionalBlock(text) {
            startProfessional(line, text: text, element: element, index: index)
            return
        }
        if readsHeading(line, text: text, element: element, index: index) { return }
        closeRecognizedSectionNumber(before: text, element: element)
        closeRecognizedHeading(before: line, text: text, element: element)
        if continues(line, text: text, element: element) {
            pending?.extend(with: text, frame: element.frame, page: element.page)
            // "O frio provoca urticária ou mudança de cor" / "na pele?": the sentence asks after all.
            if pending?.role == .paragraph, FormLayoutText.asks(text) { pending?.role = .question }
            return
        }
        closeNumberedHeading(before: line, element: element)
        flush()
        start(text, fontSize: line.fontSize, element: element, index: index)
    }

    private func isRepeatedTitle(_ text: String) -> Bool {
        guard let title = draft.title else { return false }
        return FormLayoutText.folded(FormLayoutLines.titled(text)) == FormLayoutText.folded(title)
            || FormLayoutText.folded(text) == FormLayoutText.folded(title)
    }

    static func isRequest(_ text: String) -> Bool {
        FormLayoutPhotos.isRequestLine(text) || FormLayoutFiles.isRequestLine(text)
    }

    /// A heading: not a line that asks for photos or files, even in bold over its box.
    private mutating func readsHeading(
        _ line: FormLayout.Line, text: String, element: FormLayoutOrder.Element, index: Int
    ) -> Bool {
        // In a scan, a line that starts in lowercase or after a hyphen ("sérum, hidratante, …", "-treino, creatina, …")
        // is the rest of a sentence Vision read taller, never a heading.
        guard isHeading(line), !Self.isRequest(text),
              !(FormLayoutText.asks(text) && FormLayoutText.words(of: text).count > 4),
              !isRecognized || text.first?.isUppercase == true || text.first?.isNumber == true else {
            return false
        }
        flush()
        if Self.personalInput(text) != nil {
            // "Nome  Data  Contato" in bold over the form: the client's details, which the app records.
            leaveOut(text, index: index, reason: .personalDetails)
        } else if FormLayoutLines.isStepCounter(text) || isRepeatedTitle(text) {
            // "ETAPA 2 DE 2 | COMPLEMENTO", and the title again at the top of page 2: the paper's.
            leaveOut(text, index: index, reason: .pageFurniture)
        } else {
            emitSection(text, fontSize: line.fontSize, element: element, index: index)
        }
        return true
    }

    /// The second line of a heading that wrapped ("Ficha rápida de depilação com" / "cera"): it starts in lowercase
    /// right under the heading, in about its size or after a word that cannot end it.
    private mutating func extendsHeading(
        _ line: FormLayout.Line, text: String, element: FormLayoutOrder.Element
    ) -> Bool {
        guard let tail = headingTail, pending == nil, element.page == tail.page, text.first?.isLowercase == true,
              element.frame.minY - tail.bottom < tail.fontSize * 1.2 else { return false }
        let lastWord = FormLayoutText.words(of: tail.text).last ?? ""
        guard abs(line.fontSize - tail.fontSize) <= tail.fontSize * 0.15
                || FormImportVocabulary.headingConnectors.contains(lastWord) else { return false }
        let joined = tail.text + " " + text
        // "Houve bronzeamento ou queimadura solar" / "recente?": a question read as a heading.
        if !tail.isTitle, FormLayoutText.asks(joined), let last = draft.questions.last, last.question.kind == .section {
            draft.questions.removeLast()
            if levelOneLine == last.line { levelOneSize = nil }
            headingTail = nil
            var question = FormLayoutPending(
                role: .question, text: joined, line: last.line, page: element.page, frame: element.frame,
                fontSize: body
            )
            question.lines = [joined]
            pending = question
            return true
        }
        if tail.isTitle {
            draft.title = joined
        } else if var last = draft.questions.last, last.question.kind == .section {
            last.question.text = joined
            draft.questions[draft.questions.count - 1] = last
        }
        headingTail?.text = joined
        headingTail?.bottom = element.frame.maxY
        return true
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
        let words = FormLayoutText.words(of: text)
        // On a page of one size (a Word file), a short first line that ends no sentence and is no field's label.
        let typedTitle = titleSize <= body * 1.05 && draft.leftOut.isEmpty && words.count <= 8
            && !(text.last.map { ".:;".contains($0) } ?? true) && Self.personalInput(text) == nil
            && FormLayoutText.numbered(text) == nil
        let stands = line.fontSize > body * 1.05 || FormLayoutLines.isCapitals(text, words: words) || typedTitle
        guard draft.title == nil, draft.questions.allSatisfy({ $0.question.kind == .section }), pending == nil,
              declaration == nil, element.page == 0, line.fontSize >= titleSize - 0.5, stands,
              !FormLayoutText.asks(text) else {
            return false
        }
        // The small line over a title ("ROTEIRO DE PRIMEIRA VISITA") is the paper's, not a section of the form.
        for kicker in draft.questions { leaveOut(kicker.source, index: kicker.line, reason: .notAQuestion) }
        draft.questions = []
        levelOneSize = nil
        draft.title = FormLayoutLines.titled(FormLayoutText.unnumbered(text))
        headingTail = HeadingTail(
            fontSize: line.fontSize, bottom: element.frame.maxY, page: element.page, isTitle: true,
            text: draft.title ?? text
        )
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
            if var open = pending, open.fields.isEmpty,
               open.role != .paragraph || FormLayoutText.asks(open.text)
                || open.lines.count == 1 && !open.text.hasSuffix(".") {
                open.role = .question
                open.addOptions(options, frame: element.frame, page: element.page)
                open.asksDetails = open.asksDetails || boxed.asksDetails
                pending = open
            } else if var heading = reopenedHeading(index: index, element: element) {
                heading.addOptions(options, frame: element.frame, page: element.page)
                heading.asksDetails = boxed.asksDetails
                pending = heading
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
        if adoptsLeadAsOption(boxed, options: options, line: line, element: element) { return true }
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
        if gridColumns?.count != boxes {
            if let open = pending, open.options.count == boxes {
                pending = nil
                emitSection(open.text, fontSize: 0, element: element, index: open.line, level: 2)
                gridColumns = open.options
                gridSource = open.text
            } else if let header = tableHeader(boxes: boxes, index: index) {
                takeHeader(header, element: element)
            }
        }
        flush()
        start(lead, fontSize: line.fontSize, element: element, index: index)
        if let columns = gridColumns, columns.count == boxes {
            pending?.options = columns
            pending?.optionsSource = gridSource
            pending?.isRadio = rowsTakeOne
        }
    }

    /// The line just above a table's first row, its last cells over the row's boxes ("Uma resposta por linha | Sim |
    /// Não | Não sei"): the cells are every row's options, the words before them the table's intro.
    private func tableHeader(boxes: Int, index: Int) -> TableHeader? {
        guard let previous = previousLine, previous.index == index - 1 else { return nil }
        let cells = previous.line.runs.map { FormLayoutText.withoutBlanks($0.text) }.filter { !$0.isEmpty }
        guard cells.count >= boxes else { return nil }
        let columns = Array(cells.suffix(boxes))
        guard columns.allSatisfy({ cell in
            cell.contains(where: \.isLetter) && FormLayoutText.words(of: cell).count <= 3 && !FormLayoutText.asks(cell)
        }) else { return nil }
        return TableHeader(columns: columns, lead: cells.dropLast(boxes).joined(separator: " "), line: previous.line)
    }

    /// The header read as the columns; the line the parser had opened for it is dropped, its intro kept as an
    /// instruction ("one answer per row") or the table's heading.
    private mutating func takeHeader(_ header: TableHeader, element: FormLayoutOrder.Element) {
        let cells = header.line.runs.map { FormLayoutText.withoutBlanks($0.text) }.filter { !$0.isEmpty }
        if var open = pending, open.lines.last == FormLayoutText.withoutBlanks(header.line.text) {
            open.lines.removeLast()
            pending = open.lines.isEmpty ? nil : open
        } else if var open = pending, open.options.count > cells.count, open.options.suffix(cells.count) == cells[...] {
            // A picture's header has no boxes of its own: it was read as more options of the question above.
            open.options.removeLast(cells.count)
            pending = open
        }
        flush()
        gridColumns = header.columns
        gridSource = header.line.text
        rowsTakeOne = FormLayoutCues.oneAnswerPerRow(header.lead)
        guard !header.lead.isEmpty, let index = previousLine?.index else { return }
        if FormLayoutCues.isInstruction(header.lead) {
            cues.note(header.lead)
            leaveOut(header.lead, index: index, reason: .notAQuestion)
        } else {
            emitSection(header.lead, fontSize: 0, element: element, index: index, level: 2)
        }
    }

    /// A heading right before options was their question ("Regiões de interesse" over its boxes): it is taken back
    /// from the sections and opened again.
    mutating func reopenedHeading(index: Int, element: FormLayoutOrder.Element) -> FormLayoutPending? {
        guard pending == nil, let last = draft.questions.last, last.question.kind == .section,
              last.line == index - 1, !last.question.isForProfessional,
              !FormLayoutLines.isCapitals(last.source, words: FormLayoutText.words(of: last.source)) else { return nil }
        draft.questions.removeLast()
        if levelOneLine == last.line { levelOneSize = nil }
        headingTail = nil
        return FormLayoutPending(
            role: .question, text: last.question.text, line: last.line, page: element.page, frame: element.frame,
            fontSize: body
        )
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
        let slashed = FormLayoutLines.slashOptions(line.text)
        guard let answers = FormLayoutLines.scaleRow(line) ?? slashed ?? FormLayoutLines.plainOptions(line) else {
            return false
        }
        // "Manhã / Tarde / Noite / Não varia": written as alternatives, one of them.
        if slashed != nil, open.options.isEmpty { open.isRadio = true }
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
              !(text.hasSuffix(":") && FormLayoutText.words(of: text).count <= 5 && text.first?.isUppercase == true)
        else { return false }
        let previous = open.lines.last ?? ""
        let endsOpen = !(previous.last.map { ".?:!؟？".contains($0) } ?? true)
        let startsLower = text.first?.isLowercase == true
        // Vision's line heights swing with what a line holds ("espironolactona, ácidos, …" read at 11 under a
        // first line at 17): a lowercase line right under an unfinished sentence, at its margin, goes on it. One that
        // asks stays apart: the acne scan's count of 114 still leans on those pieces (see the plan's Resume here).
        let wrapsInPicture = isRecognized && endsOpen && startsLower && !FormLayoutText.asks(text)
            && element.page == open.lastPage
            && element.frame.minY - open.lastFrame.maxY < open.fontSize * 1.2
            && abs(element.frame.minX - open.lastFrame.minX) <= open.fontSize
        guard wrapsInPicture
            || abs(line.fontSize - open.fontSize) <= max(1, open.fontSize * (isRecognized ? 0.35 : 0.12)) else {
            return false
        }
        // A question of its own after an instruction's finished sentence ("…se aplicam." / "O que quer melhorar?").
        if open.role == .paragraph || Self.isRequest(open.lines.first ?? ""), !endsOpen, !startsLower,
           FormLayoutText.asks(text) { return false }
        // "Envie duas fotos da área" / "Opcional. Envie 2 fotos …": a request's instructions, in any size.
        if Self.isRequest(open.lines.first ?? ""), open.lines.count == 1, open.options.isEmpty, open.fields.isEmpty,
           element.page == open.lastPage, element.frame.minY - open.lastFrame.maxY < line.fontSize * 2.5,
           let first = FormLayoutText.words(of: text).first,
           FormImportVocabulary.optionalWords.contains(first) || FormImportVocabulary.requiredWords.contains(first) {
            return true
        }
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
            || FormLayoutLines.inlineOptions(text) != nil || FormLayoutPhotos.isRequestLine(text)
            || FormLayoutFiles.isRequestLine(text) {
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
        headingTail = nil
    }

    mutating func leaveOut(_ text: String, index: Int, reason: FormImportLeftOut.Reason) {
        draft.leftOut.append(FormImportLeftOut(line: index, text: text, reason: reason))
    }
}
