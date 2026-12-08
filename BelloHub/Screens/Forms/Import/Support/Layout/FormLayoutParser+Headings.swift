//
//  FormLayoutParser+Headings.swift
//  BelloHub
//

import Foundation

/// A short line the parser opened as a question that turns out to head what follows, once the next line is read.
extension FormLayoutParser {
    /// "1. Região e objetivo", "Condição da pele" over a question in bigger letters: the heading of a box, not a
    /// question. Never a field's label ("Nome"), which is left out on its own.
    mutating func closeNumberedHeading(before line: FormLayout.Line, element: FormLayoutOrder.Element) {
        guard let open = pending, open.role == .question || open.role == .label, open.lines.count == 1, open.isOpen,
              // A picture's letter sizes are too rough to tell a heading by.
              !isRecognized || FormLayoutText.numbered(open.text) != nil,
              open.blankLines == 0, open.fields.isEmpty, open.options.isEmpty, !FormLayoutText.asks(open.text),
              !open.text.hasSuffix(":"), Self.personalInput(open.text) == nil,
              FormLayoutText.words(of: FormLayoutText.unnumbered(open.text)).count <= 6,
              line.fontSize >= open.fontSize + 0.4 else { return }
        pending = nil
        emitSection(open.text, fontSize: 0, element: element, index: open.line, level: 2)
    }

    /// In a picture or a scan, letter sizes are too rough for `isHeading`: a short line with no room for an answer
    /// heads what follows when the next line is a sentence of its own ("Declaração final" over its paragraph), or asks
    /// or instructs in smaller letters ("Área e histórico" over "Marque todas as regiões de interesse."). Never a
    /// field's label, an instruction, or a photo request's title over its "Opcional." (its own instructions). Over a
    /// numbered question ("1. Que horas costuma deitar…?") it heads whatever its size: Vision's line heights on a scan
    /// vary more than a heading's step over its questions (the acne scan, the Arabic picture).
    mutating func closeRecognizedHeading(
        before line: FormLayout.Line, text: String, element: FormLayoutOrder.Element
    ) {
        let numbered = FormLayoutText.numbered(text)
        let body = numbered?.rest ?? text
        guard isRecognized, let open = pending, open.role == .question || open.role == .label, open.lines.count == 1,
              open.isOpen, open.blankLines == 0, element.page == open.lastPage,
              numbered != nil || text.first?.isUppercase == true, open.text.first?.isLowercase == false,
              !FormLayoutText.asks(open.text), !open.text.hasSuffix(":"), !open.text.hasSuffix("."),
              !open.text.hasSuffix(","), FormLayoutText.numbered(open.text) == nil,
              Self.personalInput(open.text) == nil, !FormLayoutCues.isInstruction(open.text),
              FormLayoutText.words(of: open.text).count <= 6,
              !FormLayoutPhotos.isRequestLine(text),
              FormLayoutText.words(of: String(body.split(separator: ".").first ?? "")).count >= 4 else { return }
        let isSentence = FormLayoutText.words(of: text).count >= 8 && !FormLayoutText.asks(text)
        let leads = (FormLayoutText.asks(text) || FormLayoutCues.isInstruction(text))
            && open.fontSize >= line.fontSize * 1.05
        let numberedQuestion = numbered != nil && FormLayoutText.asks(text)
        guard isSentence || leads || numberedQuestion else { return }
        pending = nil
        let level = recognizedLevel(of: open.text) ?? 1
        emitSection(open.text, fontSize: 0, element: element, index: open.line, level: level)
    }

    /// "1. Hormônios, ciclo menstrual e anticoncepcional" right over "1. Se você menstrua, …": in a scan, a short
    /// numbered line that asks nothing, with the questions under it numbered again from 1, is a section's heading
    /// whatever Vision's line heights.
    mutating func closeRecognizedSectionNumber(before text: String, element: FormLayoutOrder.Element) {
        guard isRecognized, let open = pending, open.role == .question || open.role == .label, open.lines.count == 1,
              open.isOpen, open.blankLines == 0, open.fields.isEmpty, open.options.isEmpty,
              element.page == open.lastPage, let heading = FormLayoutText.numbered(open.text),
              FormLayoutText.numbered(text)?.marker == "1", heading.rest.first?.isUppercase == true,
              !FormLayoutText.asks(open.text), !open.text.hasSuffix("."), !open.text.hasSuffix(","),
              !open.text.hasSuffix(":"), FormLayoutText.words(of: heading.rest).count <= 9 else { return }
        pending = nil
        emitSection(open.text, fontSize: 0, element: element, index: open.line, level: 1)
    }

    /// A scan's heading level, where Vision's line heights cannot tell it: a numbered or lettered heading ("A. …",
    /// "6. …") is the first level, and a heading without a number under one is the second ("Rotina de manhã e à
    /// noite" under "6. Barreira cutânea, …"). Nil when the document's headings carry no numbers.
    func recognizedLevel(of text: String) -> Int? {
        guard isRecognized else { return nil }
        if FormLayoutText.numbered(text) != nil { return 1 }
        let numberedBefore = draft.questions.contains { item in
            item.question.kind == .section && FormLayoutText.numbered(item.source) != nil
        }
        return numberedBefore ? 2 : nil
    }

    /// In a scan, Vision often misses the first circle of an option line ("- Sim • Não • Não sei", "Antes ‖ • Durante
    /// ‖ …") right under a question that asks: the words before the first box are its first options, not a table
    /// row's question, and the question stays one question (it never turns into a section over its own options).
    mutating func adoptsLeadAsOption(
        _ boxed: FormLayoutLines.Boxed, options: [String], line: FormLayout.Line, element: FormLayoutOrder.Element
    ) -> Bool {
        guard isRecognized, var open = pending, open.isOpen, open.role == .question || open.role == .label,
              open.fields.isEmpty, open.options.isEmpty, open.answerLines < 1.6, FormLayoutText.asks(open.text),
              FormLayoutText.numbered(boxed.lead) == nil, !FormLayoutText.asks(boxed.lead),
              FormLayoutText.words(of: boxed.lead).count <= 4 else { return false }
        open.role = .question
        open.addOptions(leadOptions(boxed.lead, line: line) + options, frame: element.frame, page: element.page)
        open.asksDetails = open.asksDetails || boxed.asksDetails
        pending = open
        return true
    }

    /// The lead's own cells when Vision split it at wide gaps ("Faço força ‖ Dor"), each without the mark a missed
    /// circle left ("- Sim").
    private func leadOptions(_ lead: String, line: FormLayout.Line) -> [String] {
        let cells = line.runs.map { FormLayoutText.withRecognizedBoxes(FormLayoutText.withoutBlanks($0.text)) }
            .filter { !$0.isEmpty }
        let before = Array(cells.prefix { FormLayoutText.boxCount($0) == 0 })
        let leadWords = FormLayoutText.words(of: lead)
        let pieces = before.count > 1 && before.flatMap(FormLayoutText.words(of:)) == leadWords ? before : [lead]
        return pieces.flatMap(FormLayoutText.withoutMisreadBoxes)
            .map { $0.drop { !$0.isLetter && !$0.isNumber }.trimmingCharacters(in: .whitespaces) }
    }
}
