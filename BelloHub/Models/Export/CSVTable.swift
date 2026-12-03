//
//  CSVTable.swift
//  BelloHub
//

import Foundation

/// A spreadsheet as RFC 4180 text: a header row, then one row per record, every cell quoted when it holds a comma,
/// a quote, or a line break, and no cell a spreadsheet would run as a formula. UTF-8 with a BOM so Excel for Windows
/// reads accents (the import's parser accepts the same file back). Pure, so the exact bytes are tested.
struct CSVTable: Equatable, Sendable {
    let header: [String]
    let rows: [[String]]

    var text: String {
        ([header] + rows).map { row in row.map(Self.escaped).joined(separator: ",") }.joined(separator: "\r\n") + "\r\n"
    }

    var data: Data {
        Data([0xEF, 0xBB, 0xBF]) + Data(text.utf8)
    }

    static func escaped(_ cell: String) -> String {
        let text = asText(cell)
        guard text.contains(where: { $0 == "," || $0 == "\"" || $0.isNewline }) else { return text }
        return "\"" + text.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    /// Clients and the web send some of these words, and a spreadsheet runs a cell that starts with one of these
    /// signs: an apostrophe first keeps it text. A phone or a number ("+5511987654321", "--05-14") has nothing to run
    /// and stays as it is, so the import and other apps read it back.
    private static func asText(_ cell: String) -> String {
        guard let first = cell.unicodeScalars.first(where: { $0 != " " }), "=+-@\t\r\n".unicodeScalars.contains(first)
        else { return cell }
        let isNumber = "+-".unicodeScalars.contains(first)
            && cell.unicodeScalars.allSatisfy { "0123456789+-(). ".unicodeScalars.contains($0) }
        return isNumber ? cell : "'" + cell
    }
}
