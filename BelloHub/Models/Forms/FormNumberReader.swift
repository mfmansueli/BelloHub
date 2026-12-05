//
//  FormNumberReader.swift
//  BelloHub
//

import Foundation

/// How the form page reads a number a client types (`readNumber` in web/src/routes/form/customForm.ts), so the test on
/// the iPhone takes and refuses exactly what the page does. Any digits, and the marks of the reader's language: one
/// mark followed by three digits groups only when it is the language's grouping mark ("1.500" is 1500 in Portuguese and
/// 1.5 in English); with both marks the last one is the decimal. Nil when it is not a number.
enum FormNumberReader {
    static func read(_ raw: String, locale: Locale) -> Double? {
        let text = plain(raw)
        let isNegative = text.hasPrefix("-")
        let body = isNegative ? String(text.dropFirst()) : text
        guard !body.isEmpty, body.allSatisfy({ isDigit($0) || $0 == "." || $0 == "," }),
              let number = number(body, locale: locale),
              number.range(of: "^([0-9]+(\\.[0-9]*)?|\\.[0-9]+)$", options: .regularExpression) != nil,
              let value = Double(number.hasSuffix(".") ? String(number.dropLast()) : number), value.isFinite
        else { return nil }
        return isNegative ? -value : value
    }

    // MARK: - Private

    /// ASCII digits, no direction marks, spaces or apostrophes, and one kind of minus.
    private static func plain(_ raw: String) -> String {
        let dropped: Set<Unicode.Scalar> = ["\u{200E}", "\u{200F}", "\u{61C}", "'"]
        var scalars = String.UnicodeScalarView()
        for scalar in DigitNormalizer.ascii(raw).unicodeScalars
        where !dropped.contains(scalar) && !scalar.properties.isWhitespace {
            scalars.append(scalar)
        }
        let text = String(scalars)
        guard let first = text.unicodeScalars.first, [0x2212, 0x2012, 0x2013].contains(first.value) else { return text }
        return "-" + text.dropFirst()
    }

    private static func number(_ body: String, locale: Locale) -> String? {
        let dots = body.count { $0 == "." }
        let commas = body.count { $0 == "," }
        if dots > 0, commas > 0 { return bothMarks(body) }
        if dots + commas == 0 { return body }
        let mark: Character = dots > 0 ? "." : ","
        let pieces = body.split(separator: mark, omittingEmptySubsequences: false).map(String.init)
        let head = pieces[0]
        let isGrouped = (1...3).contains(head.count) && pieces.dropFirst().allSatisfy { $0.count == 3 }
        if pieces.count > 2 { return isGrouped ? pieces.joined() : nil }
        let group = DigitNormalizer.ascii(locale.groupingSeparator ?? ",")
        let decimal = DigitNormalizer.ascii(locale.decimalSeparator ?? ".")
        let groups = isGrouped && String(mark) == group && String(mark) != decimal
        return pieces.joined(separator: groups ? "" : ".")
    }

    /// "1.234,5" and "1,234.5": the last mark is the decimal, and it shows once.
    private static func bothMarks(_ body: String) -> String? {
        guard let last = body.lastIndex(where: { $0 == "." || $0 == "," }),
              body.firstIndex(of: body[last]) == last else { return nil }
        let whole = body[..<last].filter(isDigit)
        return "\(whole).\(body[body.index(after: last)...])"
    }

    private static func isDigit(_ character: Character) -> Bool { character.isASCII && character.isNumber }
}
