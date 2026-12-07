//
//  FormImportKitScore.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// One input of the import test kit scored against its case (the owner's brief, "Como rodar o pacote"): reading and
/// conversion apart, so a photo or a Word file that loses words is told from a parser that places them wrong.
///
/// - Reading: the share of the case's words (each label, option, photo instruction and consent paragraph) found in
///   what was read, and the share of labels read in the case's order.
/// - Conversion: the case's fields matched in the draft, the draft's extra questions, kind, options, order, required
///   where the document says, photo and file settings, and administrative lines that became questions.
struct FormImportKitScore {
    var input: String
    var readFound: Int
    var readTotal: Int
    var readOrder: Double
    var expected: Int
    var matched: Int
    /// Extra questions nothing marks for her to check.
    var added: [String]
    /// Extra questions marked "Review this": a decision left to her, half a fault.
    var flagged: [String]
    var wrongKind: [String]
    var wrongOptions: [String]
    var inversions: Int
    var wrongRequired: [String]
    var wrongRequests: [String]
    var adminLeaks: [String]
    var missing: [String]

    var reading: Double {
        readTotal == 0 ? 1 : (Double(readFound) / Double(readTotal) + readOrder) / 2
    }

    /// The mean of: kept, nothing added, kind, options, order, required and requests, admin lines kept out.
    var conversion: Double {
        guard expected > 0 else { return added.isEmpty ? 1 : 0 }
        let kept = Double(matched) / Double(expected)
        let extra = Double(added.count) + Double(flagged.count) / 2
        let precise = Double(matched) + extra == 0 ? 1 : Double(matched) / (Double(matched) + extra)
        let base = Double(max(matched, 1))
        let parts = [
            kept, precise, 1 - Double(wrongKind.count) / base, 1 - Double(wrongOptions.count) / base,
            1 - Double(inversions) / base, 1 - Double(wrongRequired.count + wrongRequests.count) / base,
            adminLeaks.isEmpty ? 1 : 0
        ]
        return parts.reduce(0, +) / Double(parts.count)
    }

    init(input: String, kitCase: FormImportKitCase, lines: [String], draft: FormImportDraft) {
        self.input = input
        let read = Self.normalized(lines.joined(separator: " "))
        let wanted = Self.readingWords(of: kitCase)
        readTotal = wanted.count
        readFound = wanted.filter { read.contains(Self.normalized($0)) }.count
        let positions = kitCase.items.compactMap { read.range(of: Self.normalized($0.label))?.lowerBound }
        let ordered = zip(positions, positions.dropFirst()).filter { $0 < $1 }.count
        readOrder = positions.count < 2 ? (positions.isEmpty ? 0 : 1) : Double(ordered) / Double(positions.count - 1)

        // A signature step is the client signing, not a question of the form.
        let questions = draft.questions.filter {
            $0.question.kind.isQuestion && $0.question.kind != .signature && !$0.isAddition
        }
        var used: Set<Int> = []
        var pairs: [Pair] = []
        var missing: [String] = []
        for item in kitCase.items {
            let found = questions.indices.first { index in
                !used.contains(index) && Self.same(item.label, questions[index].question.text)
            }
            guard let index = found else {
                missing.append(item.label)
                continue
            }
            used.insert(index)
            pairs.append(Pair(item: item, question: questions[index].question, index: index))
        }
        self.missing = missing
        expected = kitCase.items.count
        matched = pairs.count
        let extra = questions.indices.filter { !used.contains($0) }.map { questions[$0] }
        adminLeaks = extra.map(\.question.text).filter { text in
            kitCase.excludeFromQuestions.contains { Self.same($0, text) }
        }
        added = extra.filter { $0.review == nil }.map(\.question.text)
        flagged = extra.filter { $0.review != nil }.map(\.question.text)
        wrongKind = pairs.filter { !Self.kindMatches($0.item, $0.question) }.map(\.item.label)
        wrongOptions = pairs.filter { !Self.optionsMatch($0.item, $0.question) }.map(\.item.label)
        let order = pairs.map(\.index)
        inversions = zip(order, order.dropFirst()).filter { $0 > $1 }.count
        wrongRequired = pairs.filter { pair in
            pair.item.required.map { $0 != pair.question.isRequired } ?? false
        }.map(\.item.label)
        wrongRequests = pairs.filter { !Self.requestMatches($0.item, $0.question) }.map(\.item.label)
    }

    /// One field of the case and the draft's question it was matched with, at its place in the draft.
    struct Pair {
        var item: FormImportKitCase.Item
        var question: CustomFormQuestion
        var index: Int
    }

    // MARK: - Pieces

    static func readingWords(of kitCase: FormImportKitCase) -> [String] {
        kitCase.items.flatMap { [$0.label] + ($0.options ?? []) + ($0.instructions.map { [$0] } ?? []) }
            + (kitCase.consentParagraphsInOrder ?? [])
    }

    /// Lowercase, one space between words, no marks a form draws (( ), ○, □, *) and no leading number.
    static func normalized(_ text: String) -> String {
        var value = text.lowercased()
        for mark in ["( )", "○", "□", "*", "|"] { value = value.replacingOccurrences(of: mark, with: " ") }
        value = value.replacingOccurrences(of: "–", with: "-")
        let words = value.split(whereSeparator: { $0.isWhitespace })
        return words.joined(separator: " ")
            .replacingOccurrences(of: #"^\d+\.\s*"#, with: "", options: .regularExpression)
    }

    static func same(_ lhs: String, _ rhs: String) -> Bool {
        let left = normalized(lhs)
        let right = normalized(rhs)
        if left == right || (!left.isEmpty && right.hasPrefix(left)) { return true }
        let leftWords = Set(FormLayoutText.words(of: left))
        let rightWords = Set(FormLayoutText.words(of: right))
        guard !leftWords.isEmpty else { return false }
        return Double(leftWords.intersection(rightWords).count) / Double(leftWords.union(rightWords).count) >= 0.7
    }

    static let kinds: [String: FormQuestionKind] = [
        "text": .text, "number": .number, "yesNo": .yesNo, "singleChoice": .singleChoice,
        "multipleChoice": .multipleChoice, "photoRequest": .photoRequest, "fileRequest": .fileRequest
    ]

    static func kindMatches(_ item: FormImportKitCase.Item, _ question: CustomFormQuestion) -> Bool {
        kinds[item.kind] == question.kind
    }

    static func optionsMatch(_ item: FormImportKitCase.Item, _ question: CustomFormQuestion) -> Bool {
        guard let options = item.options, item.kind != "yesNo" else { return true }
        if question.kind == .yesNo { return options.map(normalized) == ["sim", "não"] }
        return options.map(normalized) == question.options.map { normalized($0.text) }
    }

    static func requestMatches(_ item: FormImportKitCase.Item, _ question: CustomFormQuestion) -> Bool {
        switch item.kind {
        case "photoRequest":
            guard let photo = question.photo else { return false }
            return photo.purpose.rawValue == item.purpose && photo.count == (item.count ?? 1)
                && normalized(photo.details ?? "") == normalized(item.instructions ?? "")
                && question.isRequired == (item.required ?? true)
        case "fileRequest":
            guard let file = question.file else { return false }
            return file.count == (item.count ?? 1) && question.isRequired == (item.required ?? true)
        default:
            return true
        }
    }

    /// What went wrong, for the report's notes column.
    var notes: String {
        var parts = [
            Self.note("missing", missing, 40), Self.note("added", added, 40), Self.note("flagged extra", flagged, 30),
            Self.note("kind", wrongKind, 30), Self.note("options", wrongOptions, 30),
            Self.note("requests", wrongRequests, 30)
        ].compactMap { $0 }
        if inversions > 0 { parts.append("order: \(inversions) inversions") }
        if !wrongRequired.isEmpty { parts.append("required: \(wrongRequired.count)") }
        if !adminLeaks.isEmpty { parts.append("admin as question: \(adminLeaks.count)") }
        return parts.joined(separator: " · ")
    }

    private static func note(_ name: String, _ items: [String], _ length: Int) -> String? {
        items.isEmpty ? nil : name + ": " + items.map { String($0.prefix(length)) }.joined(separator: "; ")
    }
}
