//
//  FormLayoutOrder.swift
//  BelloHub
//

import CoreGraphics
import Foundation

/// Puts a page's lines and fields in reading order (form import fidelity, C1 and C8): a two-column page is read column
/// by column, pieces of one row (a PDF often splits a line in two selections, Vision always does) become one line, and
/// repeated headers, footers and page numbers are set aside as page furniture. Pure.
nonisolated enum FormLayoutOrder {
    /// One thing on a page, in reading order: a line of text, or a field of a fillable PDF.
    enum Content: Hashable, Sendable {
        case line(FormLayout.Line)
        case field(FormLayout.Widget)
        /// A row of checkboxes or radio buttons of one group: the words before the first box (a table row's label) and
        /// the words beside each box.
        case options(lead: String, words: [String], radio: Bool, group: String)
    }

    struct Element: Hashable, Sendable {
        var page: Int
        var frame: CGRect
        var content: Content

        var isField: Bool {
            if case .field = content { return true }
            return false
        }
    }

    // MARK: - Pages

    /// Every page's elements, in reading order, and the lines set aside as furniture (header, footer, page number).
    static func elements(of layout: FormLayout) -> (elements: [Element], furniture: [String]) {
        let furniture = furnitureKeys(of: layout)
        var elements: [Element] = []
        var setAside: [String] = []
        for (index, page) in layout.pages.enumerated() {
            var lines: [FormLayout.Line] = []
            let counters = page.lines.filter { isAtEdge($0, page: page) && isPageCounter($0.text) }
            for line in page.lines {
                // "AMOSTRA SINTÉTICA PARA TESTE      1 / 1": what shares the row of a page counter is the footer too.
                let besideCounter = isAtEdge(line, page: page) && counters.contains { counter in
                    abs(counter.frame.midY - line.frame.midY) < max(counter.frame.height, line.frame.height) / 2
                }
                if besideCounter || isFurniture(line, on: page, keys: furniture) {
                    setAside.append(line.text)
                } else {
                    lines.append(line)
                }
            }
            if layout.source == .recognized { lines = FormLayoutAnswerHeader.normalized(lines) }
            elements += ordered(lines: lines, widgets: page.widgets, page: index, size: page.size)
        }
        return (elements, setAside)
    }

    /// The elements of one page: columns first, then rows, then fields placed where they sit.
    static func ordered(
        lines: [FormLayout.Line], widgets: [FormLayout.Widget], page: Int, size: CGSize
    ) -> [Element] {
        // A table's circles are cells, not a column of their own.
        let text = lines.filter { !isMarksOnly($0.text) && !isCellRow($0) }
        guard let gutter = columnGutter(text, width: size.width, blocking: lines) else {
            return placed(rows(of: lines), widgets: widgets, page: page)
        }
        let sides = lines.filter { $0.frame.maxX <= gutter || $0.frame.minX >= gutter }
        let top = sides.map(\.frame.minY).min() ?? 0
        let bottom = sides.map(\.frame.maxY).max() ?? 0
        let inZone = lines.filter { $0.frame.midY >= top && $0.frame.midY <= bottom }
        let bounds = [top] + bandCuts(inZone, gutter: gutter) + [bottom + 1]
        // Above the columns, then each band left then right (boxes side by side read row by row), then below.
        var regions: [(CGRect, Bool) -> Bool] = [{ rect, _ in rect.midY < top }]
        for (upper, lower) in zip(bounds, bounds.dropFirst()) {
            let band = { (rect: CGRect) in rect.midY >= upper && rect.midY < lower }
            regions.append { rect, isField in band(rect) && (isField ? rect.midX : rect.minX) < gutter }
            regions.append { rect, isField in band(rect) && (isField ? rect.midX : rect.minX) >= gutter }
        }
        regions.append { rect, _ in rect.midY >= bottom + 1 }
        return regions.flatMap { region in
            placed(
                rows(of: lines.filter { region($0.frame, false) }), widgets: widgets.filter { region($0.frame, true) },
                page: page
            )
        }
    }

    /// Where both columns start again at the same height after a wide gap: boxes side by side ("1. Região" beside
    /// "2. Histórico", then "3." beside "4."), read row by row. A gap of four lines or more in both columns.
    static func bandCuts(_ lines: [FormLayout.Line], gutter: CGFloat) -> [CGFloat] {
        func restarts(_ column: [FormLayout.Line]) -> [CGFloat] {
            let sorted = column.sorted { $0.frame.minY < $1.frame.minY }
            return zip(sorted, sorted.dropFirst()).compactMap { above, line in
                line.frame.minY - above.frame.maxY >= line.frame.height * 4 ? line.frame.minY : nil
            }
        }
        let left = restarts(lines.filter { $0.frame.maxX <= gutter })
        let right = restarts(lines.filter { $0.frame.minX >= gutter })
        return left.filter { cut in right.contains { abs($0 - cut) <= 3 } }.map { $0 - 1 }
    }

    /// A table's header ("Sim | Não | Não sei"): two or more short cells, none asking.
    static func isCellRow(_ line: FormLayout.Line) -> Bool {
        line.runs.count >= 2 && line.runs.allSatisfy { run in
            FormLayoutText.words(of: run.text).count <= 3 && !FormLayoutText.asks(run.text)
        }
    }

    /// A line of nothing but boxes or circles (a table row's cells).
    static func isMarksOnly(_ text: String) -> Bool {
        let rest = text.filter { !$0.isWhitespace && !FormLayoutText.boxGlyphs.contains($0) && !"()[]Oo0".contains($0) }
        return rest.isEmpty
    }

    // MARK: - Columns

    /// The x of a gap down the middle of the page that no line crosses while lines sit on both sides of it at the same
    /// heights: a two-column page. Nil for one column.
    /// `blocking`: every line, a table's cells included, which no gutter may cross.
    static func columnGutter(
        _ lines: [FormLayout.Line], width: CGFloat, blocking: [FormLayout.Line]? = nil
    ) -> CGFloat? {
        guard lines.count >= 6 else { return nil }
        var best: (x: CGFloat, score: Int)?
        for step in stride(from: width * 0.35, through: width * 0.65, by: 4) {
            let left = lines.filter { $0.frame.maxX <= step }
            let right = lines.filter { $0.frame.minX >= step }
            guard left.count >= 3, right.count >= 3 else { continue }
            let top = max(left.map(\.frame.minY).min() ?? 0, right.map(\.frame.minY).min() ?? 0)
            let bottom = min(left.map(\.frame.maxY).max() ?? 0, right.map(\.frame.maxY).max() ?? 0)
            guard bottom > top else { continue }
            let crossing = (blocking ?? lines).contains {
                $0.frame.minX < step && $0.frame.maxX > step && $0.frame.midY > top && $0.frame.midY < bottom
            }
            guard !crossing else { continue }
            // A table's circles at the right of its rows: the gutter would split the table, not two columns.
            let cutRows = (blocking ?? []).filter { marks in
                marks.frame.minX >= step && isMarksOnly(marks.text) && left.contains {
                    abs($0.frame.midY - marks.frame.midY) < max($0.frame.height, marks.frame.height) / 2
                }
            }
            guard cutRows.count < 2 else { continue }
            let beside = right.filter { line in
                left.contains { abs($0.frame.midY - line.frame.midY) < max($0.frame.height, line.frame.height) }
            }.count
            guard beside >= 2 else { continue }
            let score = min(left.count, right.count)
            if score > (best?.score ?? 0) { best = (step, score) }
        }
        return best?.x
    }

    // MARK: - Rows

    /// Lines whose middles are within half a line of each other are one row, read left to right (right to left in an
    /// Arabic row); their runs follow in that order.
    static func rows(of lines: [FormLayout.Line]) -> [FormLayout.Line] {
        var rows: [[FormLayout.Line]] = []
        for line in lines.sorted(by: { $0.frame.midY < $1.frame.midY }) {
            if let last = rows.last?.last,
               abs(last.frame.midY - line.frame.midY) < min(last.frame.height, line.frame.height) / 2 {
                rows[rows.count - 1].append(line)
            } else {
                rows.append([line])
            }
        }
        return rows.map(merged)
    }

    private static func merged(_ row: [FormLayout.Line]) -> FormLayout.Line {
        guard row.count > 1 else { return row[0] }
        let rightToLeft = row.contains { FormLayoutText.isRightToLeft($0.text) }
        let ordered = row.sorted { rightToLeft ? $0.frame.maxX > $1.frame.maxX : $0.frame.minX < $1.frame.minX }
        let frame = ordered.dropFirst().reduce(ordered[0].frame) { $0.union($1.frame) }
        return FormLayout.Line(
            text: ordered.map(\.text).joined(separator: " "), frame: frame, runs: ordered.flatMap(\.runs),
            fontSize: ordered.map(\.fontSize).max() ?? 10, isBold: ordered.allSatisfy(\.isBold)
        )
    }

    // MARK: - Fields

    /// The lines and the fields of a column in one order. The checkboxes of one group in a row take the place of the
    /// row's line: each option is the words between its box and the next one.
    private static func placed(_ lines: [FormLayout.Line], widgets: [FormLayout.Widget], page: Int) -> [Element] {
        var lines = lines
        var elements: [Element] = []
        let boxes = widgets.filter { $0.kind == .checkbox || $0.kind == .radio }
        for group in groupedRows(boxes) {
            let rowFrame = group.dropFirst().reduce(group[0].frame) { $0.union($1.frame) }
            let lineIndex = lines.firstIndex { abs($0.frame.midY - rowFrame.midY) < max($0.frame.height, 8) }
            let line = lineIndex.map { lines[$0] }
            let words = options(for: group, in: line)
            if let lineIndex { lines.remove(at: lineIndex) }
            let frame = line.map { $0.frame.union(rowFrame) } ?? rowFrame
            let content = Content.options(
                lead: words.lead, words: words.options, radio: group[0].kind == .radio, group: groupName(group[0].name)
            )
            elements.append(Element(page: page, frame: frame, content: content))
        }
        elements += lines.map { Element(page: page, frame: $0.frame, content: .line($0)) }
        let fields = widgets.filter { $0.kind != .checkbox && $0.kind != .radio }
        // A field beside a line ("Details: ____", "Signature: ____") is read right after that line, even when it
        // starts a little higher on the page; any other field where it sits.
        let anchored = fields.map { field -> (Element, CGFloat) in
            let beside = lines.filter { $0.frame.minY < field.frame.maxY && $0.frame.maxY > field.frame.minY }
                .max { overlap($0.frame, field.frame) < overlap($1.frame, field.frame) }
            let key = beside.map { $0.frame.midY + 0.01 } ?? field.frame.midY
            return (Element(page: page, frame: field.frame, content: .field(field)), key)
        }
        let keyed = elements.map { ($0, $0.frame.midY) } + anchored
        return keyed.sorted { lhs, rhs in
            let tolerance = min(lhs.0.frame.height, rhs.0.frame.height, 12) / 2
            if abs(lhs.1 - rhs.1) > tolerance { return lhs.1 < rhs.1 }
            if lhs.1 != rhs.1, lhs.0.isField != rhs.0.isField { return rhs.0.isField }
            return lhs.0.frame.minX < rhs.0.frame.minX
        }.map(\.0)
    }

    private static func overlap(_ lhs: CGRect, _ rhs: CGRect) -> CGFloat {
        min(lhs.maxY, rhs.maxY) - max(lhs.minY, rhs.minY)
    }

    /// Boxes in rows: a row is boxes of one group at the same height.
    private static func groupedRows(_ boxes: [FormLayout.Widget]) -> [[FormLayout.Widget]] {
        var rows: [[FormLayout.Widget]] = []
        for box in boxes.sorted(by: { ($0.frame.midY, $0.frame.minX) < ($1.frame.midY, $1.frame.minX) }) {
            if let last = rows.last?.last, abs(last.frame.midY - box.frame.midY) < 5,
               groupName(last.name) == groupName(box.name) {
                rows[rows.count - 1].append(box)
            } else {
                rows.append([box])
            }
        }
        return rows
    }

    /// "campo_3_opcao_2" and "campo_3_opcao_5" are one question; a radio group shares one name.
    static func groupName(_ name: String) -> String {
        name.replacingOccurrences(
            of: #"[_\-\.\s]*(?:opcao|opção|option|opt|opcion|opción|opzione|choice|item|box|cb)?[_\-\.\s]*\d+$"#,
            with: "", options: [.regularExpression, .caseInsensitive]
        )
    }

    /// The words before the first box, and beside each box: the runs after it, up to the next box.
    private static func options(
        for boxes: [FormLayout.Widget], in line: FormLayout.Line?
    ) -> (lead: String, options: [String]) {
        guard let line else { return ("", boxes.map { _ in "" }) }
        let sorted = boxes.sorted { $0.frame.minX < $1.frame.minX }
        let lead = FormLayoutText.spaced(glued(line.runs.filter { $0.frame.midX < sorted[0].frame.minX }))
        let options = sorted.enumerated().map { index, box in
            let end = index + 1 < sorted.count ? sorted[index + 1].frame.minX : .greatestFiniteMagnitude
            let runs = line.runs.filter { $0.frame.midX > box.frame.maxX && $0.frame.midX < end }
            return FormLayoutText.spaced(glued(runs))
        }
        return (lead, options)
    }

    /// Runs joined with a space only where there was one: a run split inside a word ("Eq" "uilibrada") is one word.
    private static func glued(_ runs: [FormLayout.Run]) -> String {
        var text = ""
        var lastMaxX: CGFloat?
        for run in runs.sorted(by: { $0.frame.minX < $1.frame.minX }) {
            if let lastMaxX, run.frame.minX - lastMaxX > run.frame.height * 0.2 { text += " " }
            text += run.text
            lastMaxX = run.frame.maxX
        }
        return text
    }

    // MARK: - Furniture

    /// A line's words with every digit taken out, for finding the header or footer every page repeats.
    private static func key(_ text: String) -> String {
        FormLayoutText.folded(text).filter { !$0.isNumber && !$0.isWhitespace }
    }

    /// The keys of the lines at the top or bottom of two or more pages.
    private static func furnitureKeys(of layout: FormLayout) -> Set<String> {
        guard layout.pages.count > 1 else { return [] }
        var counts: [String: Int] = [:]
        for page in layout.pages {
            let edges = Set(page.lines.filter { isAtEdge($0, page: page) }.map { key($0.text) })
            for edge in edges where !edge.isEmpty { counts[edge, default: 0] += 1 }
        }
        return Set(counts.filter { $0.value >= 2 }.keys)
    }

    private static func isAtEdge(_ line: FormLayout.Line, page: FormLayout.Page) -> Bool {
        line.frame.maxY < page.size.height * 0.07 || line.frame.minY > page.size.height * 0.93
    }

    /// "Page 3 of 13", "Página 3", "3/13", "- 3 -" at a page's top or bottom, or a line every page repeats there.
    static func isFurniture(_ line: FormLayout.Line, on page: FormLayout.Page, keys: Set<String>) -> Bool {
        guard isAtEdge(line, page: page) else { return false }
        return keys.contains(key(line.text)) || isPageCounter(line.text)
    }

    private static func isPageCounter(_ text: String) -> Bool {
        let folded = FormLayoutText.folded(text)
        let pageNumber = #"(?:^|\s)(?:page|pagina|página|pag\.|pág\.|seite|sayfa|halaman|صفحة|पृष्ठ)\s*\d+"#
        let bare = #"^\s*[-–]?\s*\d{1,3}\s*(?:/\s*\d{1,3})?\s*[-–]?\s*$"#
        return folded.range(of: pageNumber, options: .regularExpression) != nil
            || folded.range(of: bare, options: .regularExpression) != nil
    }
}
