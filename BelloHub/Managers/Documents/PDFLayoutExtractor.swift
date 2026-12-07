//
//  PDFLayoutExtractor.swift
//  BelloHub
//

import PDFKit
import UIKit

/// One page of a PDF as a `FormLayout.Page` (form import fidelity, C8): its fields (AcroForm widgets: text, checkbox,
/// radio, signature, choice) and its text layer as lines with frames, font sizes and the runs a wide gap or a box
/// splits them into. Nil when the page has no text layer that decodes (a scan, or a font with no Unicode map), so the
/// caller reads its picture with Vision instead. Not isolated: it runs off the main actor, one page at a time.
nonisolated struct PDFLayoutExtractor {
    /// Boxes a printed form puts before or after an option; a run starts at each.
    static let boxCharacters: Set<Character> = ["☐", "□", "▢", "◻", "❏", "⬜", "☑", "☒", "○", "◯", "❍"]

    func page(_ page: PDFPage) -> FormLayout.Page? {
        let bounds = page.bounds(for: .mediaBox)
        let widgets = page.annotations.compactMap { widget($0, pageHeight: bounds.height) }
        let boxes = widgets.filter { $0.kind == .checkbox || $0.kind == .radio }.map(\.frame)
        let lines = textLines(of: page, bounds: bounds, boxes: boxes)
        guard let lines else {
            return widgets.isEmpty ? nil : FormLayout.Page(size: bounds.size, lines: [], widgets: widgets)
        }
        return FormLayout.Page(size: bounds.size, lines: lines, widgets: widgets)
    }

    /// Whether the page's text layer is real text: letters, no private-use glyphs and no Arabic presentation forms
    /// (a font drawn without a Unicode map gives those, with stray symbols between them).
    static func decodes(_ text: String) -> Bool {
        guard text.contains(where: \.isLetter) else { return false }
        let odd = text.unicodeScalars.filter { scalar in
            (0xE000...0xF8FF).contains(scalar.value) || (0xFB50...0xFDFF).contains(scalar.value)
                || (0xFE70...0xFEFF).contains(scalar.value) || scalar.value == 0xFFFD
        }
        return odd.count * 50 < text.unicodeScalars.count
    }

    // MARK: - Widgets

    private func widget(_ annotation: PDFAnnotation, pageHeight: CGFloat) -> FormLayout.Widget? {
        guard annotation.type == "Widget" else { return nil }
        let frame = CGRect(
            x: annotation.bounds.minX, y: pageHeight - annotation.bounds.maxY,
            width: annotation.bounds.width, height: annotation.bounds.height
        )
        let name = annotation.fieldName ?? ""
        switch annotation.widgetFieldType {
        case .text:
            return FormLayout.Widget(kind: .text, name: name, frame: frame, isMultiline: annotation.isMultiline)
        case .button:
            switch annotation.widgetControlType {
            case .checkBoxControl: return FormLayout.Widget(kind: .checkbox, name: name, frame: frame)
            case .radioButtonControl: return FormLayout.Widget(kind: .radio, name: name, frame: frame)
            default: return nil
            }
        case .signature:
            return FormLayout.Widget(kind: .signature, name: name, frame: frame)
        case .choice:
            return FormLayout.Widget(
                kind: .choice, name: name, frame: frame, choices: annotation.choices ?? []
            )
        default:
            return nil
        }
    }

    // MARK: - Text

    /// Each text line, split into runs at wide gaps, at box characters and where a checkbox field sits in it.
    private func textLines(of page: PDFPage, bounds: CGRect, boxes: [CGRect]) -> [FormLayout.Line]? {
        guard let all = page.string, Self.decodes(all), let selection = page.selection(for: bounds) else { return nil }
        let characters = all as NSString
        return selection.selectionsByLine().compactMap { line in
            let text = (line.string ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty else { return nil }
            let frame = flipped(line.bounds(for: page), height: bounds.height)
            let font = Self.font(of: line)
            let size = Double(font?.pointSize ?? frame.height)
            let isBold = font.map {
                $0.fontDescriptor.symbolicTraits.contains(.traitBold) || $0.fontName.contains("Bold")
            } ?? false
            let range = line.range(at: 0, on: page)
            let cuts = boxes.filter { $0.minY < frame.maxY && $0.maxY > frame.minY }.map(\.midX).sorted()
            let pageText = PageText(page: page, characters: characters, height: bounds.height)
            let runs = self.runs(in: range, of: pageText, fontSize: size, cuts: cuts)
            return FormLayout.Line(
                text: text, frame: frame, runs: runs.isEmpty ? nil : runs, fontSize: size, isBold: isBold
            )
        }
    }

    private static func font(of line: PDFSelection) -> UIFont? {
        guard let attributed = line.attributedString, attributed.length > 0 else { return nil }
        return attributed.attribute(.font, at: 0, effectiveRange: nil) as? UIFont
    }

    /// The line's words grouped into runs: a new run where a box starts, where a checkbox field sits between two words
    /// (`cuts`), or where the gap to the next word is wider than one and a half letters' height: "☐ Dry ☐ Oily" or
    /// "Dry      Oily" are two runs, "Dry skin" one. Each word's frame comes from a selection of its own range, the
    /// index space PDFKit's lines use (a character's bounds by index can drift from it).
    private func runs(in range: NSRange, of pageText: PageText, fontSize: Double, cuts: [CGFloat]) -> [FormLayout.Run] {
        guard range.location != NSNotFound, range.length > 0, NSMaxRange(range) <= pageText.characters.length else {
            return []
        }
        let gap = CGFloat(max(fontSize * 1.5, 8))
        var runs: [FormLayout.Run] = []
        var words: [String] = []
        var frame = CGRect.null
        func close() {
            if !words.isEmpty, !frame.isNull {
                runs.append(FormLayout.Run(text: words.joined(separator: " "), frame: frame))
            }
            words = []
            frame = .null
        }
        for (word, wordRange) in Self.words(in: range, of: pageText.characters) {
            guard let selection = pageText.page.selection(for: wordRange) else { continue }
            let box = flipped(selection.bounds(for: pageText.page), height: pageText.height)
            let startsBox = word.first.map { Self.boxCharacters.contains($0) } ?? false
            let crossesField = !frame.isNull && cuts.contains { $0 > frame.maxX && $0 < box.minX }
            let farApart = !frame.isNull && box.minX - frame.maxX > gap
            if startsBox || crossesField || farApart { close() }
            words.append(word)
            frame = frame.union(box)
        }
        close()
        return runs
    }

    /// The words of a range (letters and marks between spaces), each with its own range.
    private static func words(in range: NSRange, of characters: NSString) -> [(String, NSRange)] {
        var words: [(String, NSRange)] = []
        var start: Int?
        for index in range.location...NSMaxRange(range) {
            let isSpace = index == NSMaxRange(range) || characters.substring(with: NSRange(location: index, length: 1))
                .trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            if isSpace, let first = start {
                let wordRange = NSRange(location: first, length: index - first)
                words.append((characters.substring(with: wordRange), wordRange))
                start = nil
            } else if !isSpace, start == nil {
                start = index
            }
        }
        return words
    }

    /// A page's text and height, for reading its characters' frames.
    private struct PageText {
        let page: PDFPage
        let characters: NSString
        let height: CGFloat
    }

    private func flipped(_ rect: CGRect, height: CGFloat) -> CGRect {
        CGRect(x: rect.minX, y: height - rect.maxY, width: rect.width, height: rect.height)
    }
}
