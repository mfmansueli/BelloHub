//
//  FormReviewContent.swift
//  BelloHub
//

import Foundation

/// Everything the review of one answer shows (FORMS-C, D133), built from the answer, the version it was given on and
/// the previous compatible answer of the same client: the questions with what the client answered, the result per
/// indicator by **her** rules (points, her range name and text, the most it can reach, the answers that counted), and
/// the comparison on the questions both versions share. Pure; the words that depend on the language come in `Words`.
/// It never judges: no better or worse, only her ranges and her words.
struct FormReviewContent: Equatable, Sendable {
    /// The language-dependent pieces: yes/no, a typed number, a range with no name ("Range 2").
    struct Words: Sendable {
        var option: @Sendable (_ id: UUID, _ text: String) -> String
        var number: @Sendable (Double) -> String
        var rangeName: @Sendable (_ range: FormRange, _ index: Int) -> String
    }

    struct AnswerRow: Identifiable, Equatable, Sendable {
        let id: UUID
        /// 1-based, in the form's order.
        let number: Int
        let question: String
        /// Nil: not answered.
        let answer: String?
        let isOptional: Bool
    }

    struct CountedRow: Identifiable, Equatable, Sendable {
        /// The question's.
        let id: UUID
        let question: String
        let answer: String
        let points: Int
    }

    struct RangeLine: Equatable, Sendable {
        let name: String
        let lower: Int
        /// Nil for the last range ("or more").
        let upper: Int?
    }

    struct Result: Identifiable, Equatable, Sendable {
        let id: UUID
        /// The indicator's name (shown only when the form has more than one).
        let name: String
        let points: Int
        let maxPoints: Int
        /// Her range's name, or "Range N".
        let rangeName: String?
        /// Her own text for that range, only when she wrote one.
        let rangeNote: String?
        let ranges: [RangeLine]
        let counted: [CountedRow]
    }

    struct ComparedIndicator: Identifiable, Equatable, Sendable {
        let id: UUID
        let name: String
        let previousPoints: Int
        let points: Int
        let previousRange: String?
        let range: String?
        /// Today's total on every question, when it differs from the shared-questions count (a question was added).
        let wholeTotal: Int?
    }

    struct ComparedRow: Identifiable, Equatable, Sendable {
        let id: UUID
        let question: String
        let before: String?
        let after: String?
        /// The same answer, even when she corrected its words between the two versions or it was picked in another
        /// order (`FormScoring.compare`).
        let isSame: Bool
    }

    struct Comparison: Equatable, Sendable {
        let previousID: UUID
        let previousDate: Date
        let previousVersion: Int
        let previousIsReviewed: Bool
        let version: Int
        let sharedCount: Int
        let questionCount: Int
        let coversWholeForm: Bool
        let indicators: [ComparedIndicator]
        let rows: [ComparedRow]

        var changedRows: [ComparedRow] { rows.filter { !$0.isSame } }
        var sameRows: [ComparedRow] { rows.filter(\.isSame) }
    }

    let answers: [AnswerRow]
    let results: [Result]
    let comparison: Comparison?

    /// Several indicators: each result and comparison says which one it is.
    var showsIndicatorNames: Bool { results.count > 1 }

    static func make(
        response: FormResponse, form: CustomForm, previous: (response: FormResponse, form: CustomForm)?, words: Words
    ) -> FormReviewContent {
        let byQuestion = values(response.answers)
        let answers = form.questions.enumerated().map { index, question in
            AnswerRow(
                id: question.id, number: index + 1, question: question.text,
                answer: answerText(byQuestion[question.id], question: question, words: words),
                isOptional: !question.isRequired
            )
        }
        return FormReviewContent(
            answers: answers, results: results(answers: response.answers, form: form, words: words),
            comparison: previous.flatMap { comparison(response: response, form: form, previous: $0, words: words) }
        )
    }

    /// What the client answered, in words: her answers' own words (Yes/No in the reader's language), a typed number,
    /// the text as written. Nil when there is no answer (or only spaces).
    static func answerText(_ value: FormAnswerValue?, question: CustomFormQuestion, words: Words) -> String? {
        switch value {
        case .text(let text):
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? nil : trimmed
        case .number(let number):
            return words.number(number)
        case .choices(let ids):
            var seen = Set<UUID>()
            let names = ids.filter { seen.insert($0).inserted }.compactMap { id in
                question.option(id).map { words.option($0.id, $0.text) }
            }
            return names.isEmpty ? nil : names.joined(separator: ", ")
        case nil:
            return nil
        }
    }

    // MARK: - Private

    private static func values(_ answers: [FormAnswer]) -> [UUID: FormAnswerValue] {
        Dictionary(answers.map { ($0.questionID, $0.value) }) { first, _ in first }
    }

    /// Each indicator's result for these answers, with the range and the answers that added points. Also the test's.
    static func results(answers: [FormAnswer], form: CustomForm, words: Words) -> [Result] {
        let score = FormScoring.score(form, answers: answers)
        return score.indicators.compactMap { scored in
            guard let indicator = form.indicator(scored.indicatorID) else { return nil }
            let sorted = FormScoring.sortedRanges(indicator.ranges)
            let ranges = sorted.indices.compactMap { index -> RangeLine? in
                guard let bounds = FormScoring.bounds(ofRangeAt: index, in: sorted) else { return nil }
                return RangeLine(
                    name: words.rangeName(sorted[index], index), lower: bounds.lower, upper: bounds.upper
                )
            }
            let note = scored.range?.note.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return Result(
                id: indicator.id, name: indicator.name, points: scored.points, maxPoints: scored.maxPoints,
                rangeName: scored.range.flatMap { range in scored.rangeIndex.map { words.rangeName(range, $0) } },
                rangeNote: note.isEmpty ? nil : note, ranges: ranges,
                counted: countedRows(scored.counted, form: form, words: words)
            )
        }
    }

    /// One row per question that added points: its answers together, with what they add up to.
    private static func countedRows(_ counted: [FormScore.Counted], form: CustomForm, words: Words) -> [CountedRow] {
        let byQuestion = Dictionary(grouping: counted, by: \.questionID)
        return form.questions.compactMap { question in
            guard let picked = byQuestion[question.id] else { return nil }
            let names = picked.compactMap { item in
                question.option(item.optionID).map { words.option($0.id, $0.text) }
            }
            return CountedRow(
                id: question.id, question: question.text, answer: names.joined(separator: ", "),
                points: picked.reduce(0) { $0 + $1.points }
            )
        }
    }

    private static func comparison(
        response: FormResponse, form: CustomForm, previous: (response: FormResponse, form: CustomForm), words: Words
    ) -> Comparison? {
        guard let compared = FormScoring.compare(
            current: form, answers: response.answers, previous: previous.form,
            previousAnswers: previous.response.answers
        ) else { return nil }
        let whole = FormScoring.score(form, answers: response.answers)
        let indicators = compared.indicators.compactMap { item -> ComparedIndicator? in
            guard let indicator = form.indicator(item.indicatorID) else { return nil }
            let total = whole.indicator(item.indicatorID)?.points
            return ComparedIndicator(
                id: item.indicatorID, name: indicator.name, previousPoints: item.previousPoints, points: item.points,
                previousRange: rangeName(item.previousPoints, indicator: indicator, words: words),
                range: rangeName(item.points, indicator: indicator, words: words),
                wholeTotal: total == item.points ? nil : total
            )
        }
        let changed = Set(compared.changedQuestionIDs)
        let now = values(response.answers)
        let before = values(previous.response.answers)
        let rows = compared.sharedQuestionIDs.compactMap { id -> ComparedRow? in
            guard let question = form.question(id) else { return nil }
            let oldQuestion = previous.form.question(id) ?? question
            return ComparedRow(
                id: id, question: question.text,
                before: answerText(before[id], question: oldQuestion, words: words),
                after: answerText(now[id], question: question, words: words), isSame: !changed.contains(id)
            )
        }
        return Comparison(
            previousID: previous.response.id, previousDate: previous.response.submittedAt,
            previousVersion: previous.response.version, previousIsReviewed: !previous.response.isNew,
            version: response.version, sharedCount: compared.sharedQuestionIDs.count,
            questionCount: form.questions.count, coversWholeForm: compared.coversWholeForm,
            indicators: indicators, rows: rows
        )
    }

    /// The range of `points` on her current ranges, so both sides of a comparison read on the same scale.
    private static func rangeName(_ points: Int, indicator: FormIndicator, words: Words) -> String? {
        let sorted = FormScoring.sortedRanges(indicator.ranges)
        guard let index = FormScoring.rangeIndex(for: points, in: sorted) else { return nil }
        return words.rangeName(sorted[index], index)
    }
}
