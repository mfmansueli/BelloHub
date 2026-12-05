//
//  ImportPhoneRules.swift
//  BelloHub
//

import Foundation

/// Which phone number of a candidate becomes the client's, and how a spreadsheet cell with several numbers is read.
/// Nothing is joined, repaired or dropped in silence (decision O of docs/plans/phone/plan.md): what cannot be read for
/// sure keeps its row visible, with why. Pure: the normalizer and the region come in, so every market is tested.
enum ImportPhoneRules {
    enum Pick: Equatable, Sendable {
        /// The source has no number: the client is imported without one (the phone is optional).
        case none
        case valid(String)
        /// A number is there but none can be taken: the row is malformed, never silently dropped.
        case invalid(ImportRowIssue)
    }

    /// The first mobile number that normalizes, else the first number that normalizes. Blank numbers are ignored. A
    /// plainly wrong number gives way to the next one; one that carries more than a number does not, because the next
    /// one may be another person's.
    static func pick(from numbers: [ImportPhoneNumber], normalizer: PhoneNormalizer, region: RegionPreset) -> Pick {
        let present = numbers.filter { !isBlank($0.raw) }
        guard !present.isEmpty else { return .none }
        for number in present.filter(\.isMobile) + present.filter({ !$0.isMobile }) {
            if isSpreadsheetNumber(number.raw) { return .invalid(.phoneSpreadsheet) }
            switch normalizer.normalize(number.raw, country: region.code) {
            case .success(let e164): return .valid(e164)
            case .failure(let reason):
                if let issue = stoppingIssue(reason, in: number.raw) { return .invalid(issue) }
            }
        }
        return .invalid(.invalidPhone)
    }

    /// The refusals no other number of the same person makes up for; nil for a plainly wrong number, or for words.
    private static func stoppingIssue(_ reason: PhoneFailureReason, in raw: String) -> ImportRowIssue? {
        switch reason {
        case .extension, .unsupportedText, .multiplePlus, .multipleNumbers, .inputTooLong:
            DigitNormalizer.digitsOnly(raw).isEmpty ? nil : .phoneExtraText
        case .engineUnavailable, .needsData: .phoneNotChecked
        case .empty, .incomplete, .tooShort, .tooLong, .unknownCallingCode, .nonGeographic, .noCountry,
             .ambiguousPrefix, .invalidForCountry, .notAContactType: nil
        }
    }

    /// The numbers written in one spreadsheet cell: "11 98765-4321 / 11 3333-4444" is two numbers. A slash, semicolon,
    /// bar, comma or line break separates numbers, except where a cut would lose digits or make another number:
    /// - a few digits after a comma, a semicolon or a slash ("3123-4567,9", "3123-4567/68") stay with the number before
    ///   them, so the whole text is refused;
    /// - an area code stays with what follows it. "0664/1234567" is one number; cut, its end would be read as a number
    ///   of Vienna. After another separator ("0664, 1234567") the whole text is refused.
    static func numbers(inCell cell: String) -> [ImportPhoneNumber] {
        if isSpreadsheetNumber(cell) { return [ImportPhoneNumber(cell)] }
        var pieces: [String] = []
        var piece = ""
        var gap = ""
        func close() {
            guard !isBlank(piece) else { return }
            let digits = DigitNormalizer.digitsOnly(piece).count
            if let last = pieces.indices.last, isTail(digits: digits, after: gap) {
                pieces[last] += gap + piece
            } else {
                pieces.append(piece)
            }
            gap = ""
            piece = ""
        }
        for character in cell {
            if character.isNewline || "/;|,".contains(character) {
                if isStart(piece, before: character) {
                    piece.append(character)
                    continue
                }
                close()
                // Nothing but spaces since the last separator: part of the gap, as in "11 3123-4567, ,9".
                gap += piece + String(character)
                piece = ""
            } else {
                piece.append(character)
            }
        }
        close()
        return pieces.map { ImportPhoneNumber($0) }
    }

    /// Whether a piece is the end of the number before it. No country has a whole number this short that a person is
    /// reached by. A slash also joins a longer end ("3123-4567/34568"): a number after it would be a whole one.
    private static func isTail(digits: Int, after gap: String) -> Bool {
        if gap.contains("/") { return (1...6).contains(digits) }
        return gap.contains(where: { ",;".contains($0) }) && (1...4).contains(digits)
    }

    /// Whether a piece is the start of the number after the separator: at most an area code, as the engine counts it.
    /// Only a slash joins one; before another separator it must look like one ("0664", "(030)", "+43").
    private static func isStart(_ piece: String, before separator: Character) -> Bool {
        guard (1...5).contains(DigitNormalizer.digitsOnly(piece).count) else { return false }
        let first = DigitNormalizer.ascii(piece).first { !$0.isWhitespace }
        return separator == "/" || first.map { "0(+".contains($0) } == true
    }

    /// A quantity the spreadsheet made of a phone: scientific notation, or a decimal tail. The second one matters most:
    /// where numbers vary in length (Italy, Germany), "0212345678.0" reads as another valid number.
    static func isSpreadsheetNumber(_ value: String) -> Bool {
        let text = DigitNormalizer.ascii(value).trimmingCharacters(in: .whitespacesAndNewlines)
        // Only the sizes a phone can have, so "2E3" in another column is not one.
        let scientific = /[+]?\d+(?:[.,]\d+)?[eE][+]?0?(?:[6-9]|1[0-4])/
        let decimal = /[+]?\d{7,}\.0{1,2}/
        return text.wholeMatch(of: scientific) != nil || text.wholeMatch(of: decimal) != nil
    }

    private static func isBlank(_ text: String) -> Bool {
        text.allSatisfy(\.isWhitespace)
    }

    /// Whether a value looks like a phone number: 7 to 15 digits and nothing but the punctuation phones use.
    /// Used to find the phone column of a file whose header says nothing. A phone the spreadsheet damaged still marks
    /// its column: without it the column would be left out, and its rows imported with no phone and no word about it.
    static func looksLikePhone(_ value: String) -> Bool {
        if isSpreadsheetNumber(value) { return true }
        let ascii = DigitNormalizer.ascii(value)
        let allowed = ascii.allSatisfy { $0.isNumber || "+-().  /\u{00A0}\u{202F}".contains($0) }
        guard allowed else { return false }
        return (7...15).contains(ascii.filter { $0.isASCII && $0.isNumber }.count)
    }
}
