//
//  FormLayoutLines.swift
//  BelloHub
//

import Foundation

/// What one line of a document is, by its words and its size against the body text (form import fidelity, C1 to C3):
/// a heading, an answer row, a scale, a "Details" label, a paper-only instruction. Pure; the parser decides with what
/// came before.
enum FormLayoutLines {
    /// A heading is at least this much bigger than the body text, or bold, or in capitals.
    static let headingRatio = 1.1
    /// An unnumbered short line only slightly bigger is a subheading (the acne form's "Rotina de manhã e à noite").
    static let subheadingRatio = 1.03

    /// The size most of the document's words are written in.
    static func bodySize(of layout: FormLayout) -> Double {
        var weights: [Double: Int] = [:]
        for line in layout.pages.flatMap(\.lines) {
            weights[(line.fontSize * 10).rounded() / 10, default: 0] += line.text.count
        }
        return weights.max { $0.value < $1.value }?.key ?? 10
    }

    /// Vision's line heights vary with accents and descenders: a recognized heading must stand out more.
    static let recognizedHeadingRatio = 1.15

    static func isHeading(
        _ line: FormLayout.Line, body: Double, bodyIsBold: Bool, isRecognized: Bool = false
    ) -> Bool {
        let text = line.text.trimmingCharacters(in: .whitespaces)
        let words = FormLayoutText.words(of: text)
        guard text.contains(where: \.isLetter), !FormLayoutText.asks(text), words.count <= 14,
              !text.hasSuffix("."), !text.hasSuffix(","), FormLayoutText.boxCount(text) == 0 else { return false }
        // Vision's taller lines are not always bigger letters: a recognized line that goes on after a colon is a label
        // and its words ("Preenchimento profissional: Registrar distribuição, …"), the start of a paragraph.
        if isRecognized, goesOnAfterColon(text) { return false }
        let bigger = line.fontSize >= body * (isRecognized ? recognizedHeadingRatio : headingRatio)
        let bold = line.isBold && !bodyIsBold
        // A scan's numbered heading is short; "3. Com que frequência consome doces, chocolate, açúcar, …" read taller
        // is a question.
        if FormLayoutText.numbered(text) != nil { return (bigger || bold) && (!isRecognized || words.count <= 10) }
        if bigger || bold || isCapitals(text, words: words) { return true }
        return !isRecognized && line.fontSize >= body * subheadingRatio && words.count <= 8 && !text.hasSuffix(":")
    }

    /// "Label: words" with words after the colon.
    static func goesOnAfterColon(_ text: String) -> Bool {
        guard let colon = text.firstIndex(of: ":") else { return false }
        return text[text.index(after: colon)...].contains(where: \.isLetter)
    }

    /// "FOR OFFICE USE ONLY": four letters or more, all capitals, a few words.
    static func isCapitals(_ text: String, words: [String]) -> Bool {
        let letters = text.filter(\.isLetter)
        return letters.count >= 4 && words.count <= 8 && letters == letters.uppercased()
            && letters != letters.lowercased()
    }

    /// "FICHA DE ANAMNESE" as "Ficha de anamnese"; a title in mixed case stays as it is.
    static func titled(_ heading: String) -> String {
        let letters = heading.filter(\.isLetter)
        guard letters == letters.uppercased(), letters != letters.lowercased() else { return heading }
        let lower = heading.lowercased()
        return lower.prefix(1).uppercased() + lower.dropFirst()
    }

    /// "Details:", "Qual?", "Especifique:" alone on a line.
    static func isDetailsLabel(_ text: String) -> Bool {
        let words = FormLayoutText.words(of: text)
        return !words.isEmpty && words.count <= 2 && FormImportVocabulary.details.contains(words.joined(separator: " "))
    }

    static func isPDFInstruction(_ text: String) -> Bool {
        let folded = FormLayoutText.folded(text)
        return FormImportVocabulary.pdfInstructions.contains { folded.contains($0) }
    }

    static func startsPDFBlock(_ text: String) -> Bool {
        let folded = FormLayoutText.folded(text)
        return FormImportVocabulary.pdfBlocks.contains { folded.hasPrefix($0) }
    }

    static func startsProfessionalBlock(_ text: String) -> Bool {
        let folded = FormLayoutText.folded(FormLayoutText.unnumbered(text))
        return FormImportVocabulary.professional.contains { folded.hasPrefix($0) }
    }

    /// "0 1 2 … 10" under a question.
    static func scaleRow(_ line: FormLayout.Line) -> [String]? {
        let pieces = line.text.split(whereSeparator: \.isWhitespace).map(String.init)
        return FormLayoutChoice.isScale(pieces) ? pieces : nil
    }

    /// "ETAPA 2 DE 2", "Step 1 of 3", "Parte 1/2": where the paper is, not a part of the form.
    static func isStepCounter(_ text: String) -> Bool {
        let folded = FormLayoutText.folded(text)
        return folded.range(of: #"\b\d+\s*(?:de|of|di|du|von|/)\s*\d+\b"#, options: .regularExpression) != nil
            && isCapitals(text, words: FormLayoutText.words(of: text))
    }

    /// "Sim / Não", "Manhã / Tarde / Noite / Não varia" under a question: short answers split by slashes.
    static func slashOptions(_ text: String) -> [String]? {
        guard text.contains("/"), !FormLayoutText.asks(text) else { return nil }
        let parts = text.split(separator: "/").map { $0.trimmingCharacters(in: .whitespaces) }
        guard parts.count >= 2, parts.allSatisfy({ part in
            part.contains(where: \.isLetter) && FormLayoutText.words(of: part).count <= 4 && !part.hasSuffix(":")
        }) else { return nil }
        return parts
    }

    /// A row of short answers without boxes ("Dry      Oily      Combination"), as runs a wide gap splits.
    static func plainOptions(_ line: FormLayout.Line) -> [String]? {
        let runs = line.runs.map { FormLayoutText.withoutBlanks($0.text) }.filter { !$0.isEmpty }
        guard runs.count >= 2, FormLayoutText.numbered(line.text) == nil else { return nil }
        let short = runs.allSatisfy { run in
            FormLayoutText.words(of: run).count <= 5 && !FormLayoutText.asks(run) && !run.hasSuffix(":")
        }
        return short ? runs : nil
    }

    /// A line split at its boxes.
    struct Boxed: Equatable {
        /// The words before the first box: a table row's label, or the question itself.
        var lead: String
        var options: [String]
        /// "Qual?" after the last option: the choice takes a few words too.
        var asksDetails: Bool
    }

    /// The words of a line split at its boxes: what comes before the first box, and each option after one.
    /// "( ) sim ( ) não Qual?" gives the options "sim" and "não", and says the last one asks for details.
    static func boxed(_ text: String) -> Boxed? {
        guard FormLayoutText.boxCount(text) >= 1 else { return nil }
        let parts = FormLayoutText.splitOnBoxes(text)
        var options = parts.dropFirst().map { $0.trimmingCharacters(in: CharacterSet(charactersIn: " ,;/|")) }
        var asksDetails = false
        if let last = options.last, FormLayoutText.asks(last) {
            let words = last.split(separator: " ").map(String.init)
            if let cut = words.firstIndex(where: { word in
                FormImportVocabulary.details.contains(FormLayoutText.words(of: word).joined())
            }) {
                options[options.count - 1] = words[..<cut].joined(separator: " ")
                asksDetails = true
            }
        }
        return Boxed(lead: FormLayoutText.withoutColon(parts[0]), options: options, asksDetails: asksDetails)
    }

    /// Options listed in the question's own line ("Skin type: dry / oily / normal", "Sim / Não"), after its last "?"
    /// or its first ":"; nil unless two or more short ones.
    static func inlineOptions(_ text: String) -> (question: String, options: [String])? {
        let cut = text.lastIndex { FormLayoutText.isQuestionMark($0) } ?? text.firstIndex(of: ":")
        guard let cut else { return nil }
        let question = String(text[...cut]).trimmingCharacters(in: .whitespaces)
        let tail = String(text[text.index(after: cut)...])
        // A list that runs on ("…, seca,") goes on in the next line: the sentence is not over.
        let ending = tail.trimmingCharacters(in: .whitespaces)
        guard tail.count <= 90, !ending.hasSuffix(","), !ending.hasSuffix(";") else { return nil }
        let items = tail.components(separatedBy: CharacterSet(charactersIn: ",;/|"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines.union(CharacterSet(charactersIn: ".()"))) }
            .filter { !$0.isEmpty }
        guard items.count >= 2, items.allSatisfy({ item in
            item.contains(where: \.isLetter) && FormLayoutText.words(of: item).count <= 4 && !FormLayoutText.asks(item)
                && item.count <= 40
        }) else { return nil }
        let shown = question.hasSuffix(":") ? FormLayoutText.withoutColon(question) : question
        return (shown, items)
    }
}
