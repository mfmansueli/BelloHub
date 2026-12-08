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
        emitSection(open.text, fontSize: 0, element: element, index: open.line, level: 1)
    }
}
