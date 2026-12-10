//
//  FormLayoutAnswerHeader.swift
//  BelloHub
//

import CoreGraphics
import Foundation

/// A table read from a picture (form import fidelity, kit case 05): a header of answers ("Sim | Não | Não sei") over
/// rows of questions, each with a circle under every answer. Vision reads the circles as "O", "o" or "0", misses some,
/// and puts the header on a line of its own a little above the table's intro ("Uma resposta por linha"), so the header
/// was read as more options of the question above and the circles as text. Rewritten in the shape a PDF gives
/// (`FormLayoutParser` reads it as a grid): the intro and the header on one line, then each row as its question and one
/// ○ per answer. Pure.
nonisolated enum FormLayoutAnswerHeader {
    /// The page's lines with each such table rewritten; anything else as it was.
    static func normalized(_ lines: [FormLayout.Line]) -> [FormLayout.Line] {
        var lines = lines
        for header in lines.filter(isHeader).sorted(by: { $0.frame.minY < $1.frame.minY }) {
            guard lines.contains(header), let table = table(under: header, in: lines) else { continue }
            let removed = Set([header] + (table.lead.map { [$0] } ?? []) + table.rows + table.marks)
            lines.removeAll { removed.contains($0) }
            lines.append(merged(header, lead: table.lead))
            lines += table.rows.map { row(of: $0, under: header) }
        }
        return lines
    }

    /// Two or more short answers side by side, none asking and none a box: "Sim | Não | Não sei", "Yes | No".
    static func isHeader(_ line: FormLayout.Line) -> Bool {
        line.runs.count >= 2 && line.runs.allSatisfy { run in
            let cell = FormLayoutText.withoutBlanks(run.text)
            return cell.contains(where: \.isLetter) && FormLayoutText.words(of: cell).count <= 3
                && !FormLayoutText.asks(cell) && !cell.contains(where: FormLayoutText.boxGlyphs.contains)
                && !cell.contains("(") && !cell.contains("[")
        }
    }

    // MARK: - Private

    private struct Table {
        var lead: FormLayout.Line?
        var rows: [FormLayout.Line]
        var marks: [FormLayout.Line]
    }

    /// The table under the header: at most one line beside it that does not ask (its intro), then two or more
    /// questions left of it, one under the other, and the circles beside them.
    private static func table(under header: FormLayout.Line, in lines: [FormLayout.Line]) -> Table? {
        let height = header.frame.height
        let left = lines.filter { line in
            line != header && line.frame.maxX <= header.frame.minX && line.frame.midY > header.frame.minY
                && !FormLayoutOrder.isMarksOnly(line.text)
        }.sorted { $0.frame.minY < $1.frame.minY }
        var rest = left[...]
        var lead: FormLayout.Line?
        if let first = rest.first, !FormLayoutText.asks(first.text),
           abs(first.frame.midY - header.frame.midY) < max(height, first.frame.height) * 1.5 {
            lead = first
            rest = rest.dropFirst()
        }
        var rows: [FormLayout.Line] = []
        var bottom = max(header.frame.maxY, lead?.frame.maxY ?? 0)
        for line in rest {
            guard FormLayoutText.asks(questionText(line)),
                  line.frame.minY - bottom < line.frame.height * 4 else { break }
            rows.append(line)
            bottom = line.frame.maxY
        }
        guard rows.count >= 2 else { return nil }
        let marks = lines.filter { line in
            FormLayoutOrder.isMarksOnly(line.text) && line.frame.minX >= header.frame.minX - height * 3
                && line.frame.maxX <= header.frame.maxX + height * 3
                && rows.contains { abs($0.frame.midY - line.frame.midY) < max($0.frame.height, line.frame.height) }
        }
        return Table(lead: lead, rows: rows, marks: marks)
    }

    /// The row's words without the circles Vision read on it.
    private static func questionRuns(_ line: FormLayout.Line) -> [FormLayout.Run] {
        line.runs.filter { !FormLayoutOrder.isMarksOnly($0.text) }
    }

    private static func questionText(_ line: FormLayout.Line) -> String {
        questionRuns(line).map(\.text).joined(separator: " ")
    }

    /// "Uma resposta por linha | Sim | Não | Não sei", where the header sits.
    private static func merged(_ header: FormLayout.Line, lead: FormLayout.Line?) -> FormLayout.Line {
        guard let lead else { return header }
        let runs = lead.runs + header.runs
        return FormLayout.Line(
            text: runs.map(\.text).joined(separator: " "),
            frame: CGRect(x: lead.frame.minX, y: header.frame.minY, width: header.frame.maxX - lead.frame.minX,
                          height: header.frame.height),
            runs: runs, fontSize: max(header.fontSize, lead.fontSize)
        )
    }

    /// The question and one circle under each answer of the header.
    private static func row(of line: FormLayout.Line, under header: FormLayout.Line) -> FormLayout.Line {
        let circles = header.runs.map { cell in
            FormLayout.Run(
                text: "○", frame: CGRect(x: cell.frame.midX - 4, y: line.frame.midY - 4, width: 8, height: 8),
                confidence: 1
            )
        }
        let runs = questionRuns(line) + circles
        let frame = runs.dropFirst().reduce(runs[0].frame) { $0.union($1.frame) }
        return FormLayout.Line(text: runs.map(\.text).joined(separator: " "), frame: frame, runs: runs,
                               fontSize: line.fontSize)
    }
}
