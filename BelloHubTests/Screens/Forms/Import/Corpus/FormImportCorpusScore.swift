//
//  FormImportCorpusScore.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// The fidelity of one draft against its golden, criterion by criterion (C1 to C10 of
/// docs/plans/form-import-fidelity-2026-12.md), each from 0 to 1, nil where the fixture has nothing to score.
struct FormImportCorpusScore {
    var fixture: String
    var scores: [String: Double?]
    var questions: (expected: Int, found: Int)
    var reviews: Int

    static let criteria = ["C1", "C2", "C3", "C4", "C5", "C6", "C7", "C8", "C9", "C10"]

    init(fixture: String, golden: FormImportGolden, actual: FormImportGolden, draft: FormImportDraft,
         progressIsWhole: Bool) {
        self.fixture = fixture
        let pairs = Self.aligned(golden.items, actual.items)
        var scores: [String: Double?] = [:]
        scores["C1"] = Self.share(golden.items.filter { $0.kind == "section" }) { item in
            pairs.first { $0.0 == item }.map { $0.1.text == item.text && $0.1.level == item.level } ?? false
        }
        let matched = pairs.filter { $0.0.kind != "section" }
        scores["C2"] = Self.ratio(matched.filter { $0.0.text == $0.1.text && $0.0.options == $0.1.options }.count,
                                  matched.count)
        scores["C3"] = Self.ratio(matched.filter { lhs, rhs in
            lhs.kind == rhs.kind && lhs.input == rhs.input && lhs.options == rhs.options && lhs.details == rhs.details
        }.count, matched.count)
        scores["C4"] = Self.kindScore("photo", golden: golden, actual: actual, pairs: pairs) { lhs, rhs in
            lhs.count == rhs.count && lhs.labels == rhs.labels && lhs.required == rhs.required
        }
        scores["C5"] = Self.kindScore("signature", golden: golden, actual: actual, pairs: pairs) { $0.text == $1.text }
        scores["C6"] = Self.flagScore(golden: golden, actual: actual, pairs: pairs)
        let found = draft.documentQuestions.filter { !$0.question.isForProfessional }.count
        let kept = Self.ratio(pairs.count, golden.items.count) ?? 1
        let flagged = Self.ratio(pairs.filter { $0.0.review == $0.1.review }.count, pairs.count) ?? 1
        scores["C7"] = (found == golden.questionCount ? 1 : 0.5) * kept * (0.5 + flagged / 2)
        scores["C8"] = golden.source == actual.source ? 1 : 0
        let form = CustomForm(title: draft.title ?? "Form", details: draft.details,
                              questions: draft.questions.map(\.question), createdAt: Date(timeIntervalSince1970: 0))
        let fits = CustomFormRules.sizeIssues(form).isEmpty && CustomFormRules.publishedBytes(form) < 1024 * 1024
        scores["C9"] = fits ? 1 : 0
        scores["C10"] = progressIsWhole ? 1 : 0
        self.scores = scores
        questions = (golden.questionCount, found)
        reviews = draft.questions.filter { $0.review != nil }.count
    }

    var total: Double {
        let values = scores.values.compactMap { $0 }
        return values.isEmpty ? 0 : values.reduce(0, +) / Double(values.count)
    }

    // MARK: - Alignment

    /// The golden items paired with the draft's in order: the longest run of pairs whose words mostly agree.
    static func aligned(
        _ golden: [FormImportGolden.Item], _ actual: [FormImportGolden.Item]
    ) -> [(FormImportGolden.Item, FormImportGolden.Item)] {
        let rows = golden.count
        let columns = actual.count
        var table = Array(repeating: Array(repeating: 0, count: columns + 1), count: rows + 1)
        for row in stride(from: rows - 1, through: 0, by: -1) {
            for column in stride(from: columns - 1, through: 0, by: -1) {
                table[row][column] = agrees(golden[row], actual[column])
                    ? table[row + 1][column + 1] + 1 : max(table[row + 1][column], table[row][column + 1])
            }
        }
        var pairs: [(FormImportGolden.Item, FormImportGolden.Item)] = []
        var row = 0
        var column = 0
        while row < rows, column < columns {
            if agrees(golden[row], actual[column]) {
                pairs.append((golden[row], actual[column]))
                row += 1
                column += 1
            } else if table[row + 1][column] >= table[row][column + 1] {
                row += 1
            } else {
                column += 1
            }
        }
        return pairs
    }

    static func agrees(_ lhs: FormImportGolden.Item, _ rhs: FormImportGolden.Item) -> Bool {
        guard (lhs.kind == "section") == (rhs.kind == "section") else { return false }
        let left = Set(FormLayoutText.words(of: lhs.text))
        let right = Set(FormLayoutText.words(of: rhs.text))
        guard !left.isEmpty || !right.isEmpty else { return lhs.options == rhs.options }
        return Double(left.intersection(right).count) / Double(max(left.union(right).count, 1)) >= 0.6
    }

    // MARK: - Pieces

    private static func ratio(_ part: Int, _ whole: Int) -> Double? {
        whole == 0 ? nil : Double(part) / Double(whole)
    }

    private static func share(_ items: [FormImportGolden.Item], _ isRight: (FormImportGolden.Item) -> Bool) -> Double? {
        ratio(items.filter(isRight).count, items.count)
    }

    private static func kindScore(
        _ kind: String, golden: FormImportGolden, actual: FormImportGolden,
        pairs: [(FormImportGolden.Item, FormImportGolden.Item)],
        same: (FormImportGolden.Item, FormImportGolden.Item) -> Bool
    ) -> Double? {
        let expected = golden.items.filter { $0.kind == kind }
        let extra = actual.items.filter { $0.kind == kind }.count - expected.count
        guard !expected.isEmpty else { return extra > 0 ? 0 : nil }
        let right = pairs.filter { $0.0.kind == kind && $0.1.kind == kind && same($0.0, $0.1) }.count
        return Double(right) / Double(expected.count + max(extra, 0))
    }

    private static func flagScore(
        golden: FormImportGolden, actual: FormImportGolden, pairs: [(FormImportGolden.Item, FormImportGolden.Item)]
    ) -> Double? {
        let expected = golden.items.filter { $0.professional == true }
        let extra = actual.items.filter { $0.professional == true }.count - expected.count
        guard !expected.isEmpty else { return extra > 0 ? 0 : nil }
        let right = pairs.filter { $0.0.professional == true && $0.1.professional == true }.count
        return Double(right) / Double(expected.count + max(extra, 0))
    }
}
