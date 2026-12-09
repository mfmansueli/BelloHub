//
//  ConsentPaperRules.swift
//  BelloHub
//

import CoreGraphics
import Foundation

/// Her paper consent as text for the consent editor (forms plan decision 8, F5c, D226), with no IO and no model: the
/// lines Vision or the PDF gave, in reading order, joined back into the paragraphs the paper prints; only spaces and a
/// word broken at a line's end are fixed (`FormLayoutText.joined`), never a word changed, so the text she checks is
/// what the paper says and its code (`ConsentTextHash`) is taken from what she saves. A line that asks for a signature,
/// initials, a date or a name is not copied: the signing asks for those itself. A short title in capitals, bold or
/// bigger at the top becomes the consent's name. Words Vision was unsure of come with its other readings
/// (`ConsentPaperWords`).
enum ConsentPaperRules {
    /// A line that asks for a signature or a date has at most this many words besides its blank.
    static let markWords = 6
    /// A gap between two lines taller than this share of a line starts a paragraph.
    static let paragraphGap = 0.8
    /// A sentence that ends a line shorter than this share of the page's lines ends its paragraph.
    static let shortLine = 0.75
    /// A title has at most this many words.
    static let titleWords = 10

    static func reading(of layout: FormLayout) -> ConsentPaperText {
        var marks: [ConsentPaperMark] = []
        var kept: [Placed] = []
        var number = 0
        for (page, lines) in layout.pages.map(\.lines).enumerated() {
            for line in lines {
                number += 1
                let words = line.text.trimmingCharacters(in: .whitespaces)
                if words.isEmpty || FormLayoutText.isBlankLine(words) || isPageNumber(words) { continue }
                let kinds = markKinds(of: words)
                guard kinds.isEmpty else {
                    marks += kinds.map { ConsentPaperMark(kind: $0, source: words, line: number) }
                    continue
                }
                kept.append(Placed(line: line, page: page))
            }
        }
        var title: String?
        if kept.count > 1, isTitle(kept[0].line, bodySize: FormLayoutLines.bodySize(of: layout)) {
            title = FormLayoutLines.titled(kept.removeFirst().line.text.trimmingCharacters(in: .whitespaces))
        }
        let text = paragraphs(of: kept)
            .map { FormLayoutText.joined($0.map(\.line.text)) }
            .joined(separator: "\n\n")
        return ConsentPaperText(
            title: title, text: text, marks: marks, uncertain: ConsentPaperWords.uncertain(in: kept.map(\.line))
        )
    }

    /// The consent's name: the paper's own title, or the file's name without its extension.
    static func title(of reading: ConsentPaperText, fileName: String?) -> String? {
        if let title = reading.title, !title.isEmpty { return title }
        guard let fileName else { return nil }
        let base = (fileName as NSString).deletingPathExtension.trimmingCharacters(in: .whitespaces)
        return base.isEmpty ? nil : base
    }

    /// A line kept for the text, with the page it is on.
    struct Placed {
        let line: FormLayout.Line
        let page: Int
    }

    // MARK: - Paragraphs

    /// The kept lines grouped as the paper's paragraphs.
    static func paragraphs(of lines: [Placed]) -> [[Placed]] {
        let widest = Dictionary(grouping: lines, by: \.page).mapValues { $0.map(\.line.frame.width).max() ?? 0 }
        let longest = lines.map { $0.line.text.count }.max() ?? 0
        var result: [[Placed]] = []
        for placed in lines {
            if let previous = result.last?.last,
               !startsParagraph(placed, after: previous, widest: widest[previous.page] ?? 0, longest: longest) {
                result[result.count - 1].append(placed)
            } else {
                result.append([placed])
            }
        }
        return result
    }

    /// A new paragraph: after a gap, at a numbered or bulleted line, after a colon, or after a sentence that ends a
    /// short line; on a new page only after a sentence's end.
    static func startsParagraph(_ placed: Placed, after previous: Placed, widest: CGFloat, longest: Int) -> Bool {
        let before = previous.line.text.trimmingCharacters(in: .whitespaces)
        guard placed.page == previous.page else { return endsSentence(before) }
        let line = placed.line
        let gap = line.frame.minY - previous.line.frame.maxY
        if gap > max(line.frame.height, previous.line.frame.height) * paragraphGap { return true }
        if FormLayoutText.numbered(line.text) != nil || startsWithBullet(line.text) { return true }
        if before.hasSuffix(":") { return true }
        guard endsSentence(before) else { return false }
        return previous.line.frame.width < widest * shortLine || Double(before.count) < Double(longest) * shortLine
    }

    static func endsSentence(_ text: String) -> Bool {
        guard let last = text.last else { return false }
        return ".!?;؟。".contains(last)
    }

    private static func startsWithBullet(_ text: String) -> Bool {
        guard let first = text.trimmingCharacters(in: .whitespaces).first else { return false }
        return "•-–—*·▪".contains(first)
    }

    // MARK: - Lines that are not text

    /// What a line asks for when it is a signature, initials, date or name line: a short label, with a blank or a
    /// colon, or alone in capitals at its start ("Signature", "Place and date"). A sentence of the text never is: it
    /// has more words, or it does not start the line, or it ends with a full stop.
    static func markKinds(of text: String) -> [ConsentPaperMark.Kind] {
        guard !FormLayoutText.asks(text) else { return [] }
        let label = FormLayoutText.withoutColon(FormLayoutText.withoutBlanks(text))
        let words = FormLayoutText.words(of: label)
        guard !words.isEmpty, words.count <= markWords else { return [] }
        let isLabel = text.contains("_") || text.contains("…") || text.contains("....") || text.contains(":")
        let isBare = words.count <= 3 && label.first?.isUppercase == true && !endsSentence(label)
        guard isLabel || isBare else { return [] }
        let found: (([String]) -> Bool) = { phrases in
            isLabel ? Self.contains(words, any: phrases) : Self.starts(words, with: phrases)
        }
        var kinds: [ConsentPaperMark.Kind] = []
        if found(FormImportVocabulary.initials) { kinds.append(.initials) }
        if found(FormImportVocabulary.signature) { kinds.append(.signature) }
        if found(birthWords) || found(FormImportVocabulary.phone + FormImportVocabulary.email
            + FormImportVocabulary.address) {
            kinds.append(.personal)
        } else if found(FormImportVocabulary.date + FormImportVocabulary.place) {
            kinds.append(.date)
        }
        if found(FormImportVocabulary.name) { kinds.append(.name) }
        return kinds
    }

    /// A birth date is the client's, already in her record, not the day she signs.
    static let birthWords: [String] = [
        "nascimento", "birth", "nacimiento", "nascita", "naissance", "geburtsdatum", "doğum", "lahir", "الميلاد",
        "जन्म"
    ].map(FormLayoutText.folded)

    private static func contains(_ words: [String], any phrases: [String]) -> Bool {
        let line = " " + words.joined(separator: " ") + " "
        return phrases.contains { line.contains(" " + FormLayoutText.words(of: $0).joined(separator: " ") + " ") }
    }

    private static func starts(_ words: [String], with phrases: [String]) -> Bool {
        let line = words.joined(separator: " ") + " "
        return phrases.contains { line.hasPrefix(FormLayoutText.words(of: $0).joined(separator: " ") + " ") }
    }

    /// "3", "Page 2", "1/4", "Página 2 de 3": a page's number, printed on every page.
    static func isPageNumber(_ text: String) -> Bool {
        let words = FormLayoutText.words(of: text)
        guard !words.isEmpty, words.count <= 4, words.contains(where: { $0.allSatisfy(\.isNumber) }) else {
            return false
        }
        return words.allSatisfy { $0.allSatisfy(\.isNumber) || pageWords.contains($0) }
    }

    private static let pageWords: Set<String> = [
        "page", "pagina", "pag", "p", "seite", "sayfa", "halaman", "hal", "of", "de", "di", "von", "sur", "dari"
    ]

    /// A short line at the top in capitals, bold or bigger than the text, with no full stop.
    static func isTitle(_ line: FormLayout.Line, bodySize: Double) -> Bool {
        let text = line.text.trimmingCharacters(in: .whitespaces)
        let words = FormLayoutText.words(of: text)
        guard !words.isEmpty, words.count <= titleWords, !endsSentence(text), !text.hasSuffix(":") else {
            return false
        }
        let letters = text.filter(\.isLetter)
        let capitals = letters.count >= 3 && letters == letters.uppercased() && letters != letters.lowercased()
        return capitals || line.isBold || line.fontSize >= bodySize * FormLayoutLines.headingRatio
    }
}
