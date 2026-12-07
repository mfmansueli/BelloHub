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
        /// The questions that can add points and did not: answered with a zero, or left empty.
        let uncounted: [UncountedRow]
    }

    struct UncountedRow: Identifiable, Equatable, Sendable {
        /// The question's.
        let id: UUID
        let question: String
        /// Nil: not answered, which is not the same as an answer worth zero.
        let answer: String?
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
        /// Her ranges were others when the answer before came; both answers read on today's.
        let rangesChanged: Bool
    }

    struct ComparedRow: Identifiable, Equatable, Sendable {
        let id: UUID
        let question: String
        /// The question as the answer before read it, when she has rewritten it since.
        let earlierQuestion: String?
        let before: String?
        let after: String?
        /// The same answer read other words the time before (`before` has them).
        let answerReworded: Bool
        /// The same answer, even when she corrected its words between the two versions or it was picked in another
        /// order (`FormScoring.compare`).
        let isSame: Bool
    }

    struct Comparison: Equatable, Sendable {
        /// When this answer came, beside the one before.
        let date: Date
        let previousID: UUID
        let previousDate: Date
        let previousVersion: Int
        let previousIsReviewed: Bool
        let version: Int
        let sharedCount: Int
        let questionCount: Int
        /// The questions of the answer before that this version no longer asks.
        let removedCount: Int
        /// This version asks questions the answer before did not have.
        let hasNewQuestions: Bool
        let coversWholeForm: Bool
        /// A more recent answer is not compared: its version is not on this iPhone.
        let skipsMissingVersion: Bool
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
        response: FormResponse, form: CustomForm, previous: (response: FormResponse, form: CustomForm)?,
        skipsMissingVersion: Bool = false, words: Words
    ) -> FormReviewContent {
        let byQuestion = values(response.answers)
        let details = Dictionary(response.answers.compactMap { answer in
            answer.details.map { (answer.questionID, $0) }
        }) { first, _ in first }
        // Headings are not answered (form import fidelity, C1): the rows number the questions only.
        let answers = form.questions.filter(\.kind.isQuestion).enumerated().map { index, question in
            AnswerRow(
                id: question.id, number: index + 1, question: question.text,
                answer: answerText(
                    byQuestion[question.id], details: details[question.id], question: question, words: words
                ),
                isOptional: !question.isRequired
            )
        }
        return FormReviewContent(
            answers: answers, results: results(answers: response.answers, form: form, words: words),
            comparison: previous.flatMap {
                comparison(
                    response: response, form: form, previous: $0, skipsMissingVersion: skipsMissingVersion,
                    words: words
                )
            }
        )
    }

    /// What the client answered, in words: her answers' own words (Yes/No in the reader's language), a typed number,
    /// the text as written. Nil when there is no answer (or only spaces).
    static func answerText(_ value: FormAnswerValue?, question: CustomFormQuestion, words: Words) -> String? {
        FormsWording.answer(value, to: question, option: words.option, number: words.number)
    }

    /// The answer with the few words she added after it (C3): "Yes · my mother, as a teen", or the words alone. A
    /// signature counts only for the exact words of its question (C5).
    static func answerText(
        _ value: FormAnswerValue?, details: String?, question: CustomFormQuestion, words: Words
    ) -> String? {
        if case .signature(let signature) = value, !signature.signs(question.text) { return nil }
        let answer = answerText(value, question: question, words: words)
        let extra = details?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !extra.isEmpty else { return answer }
        return answer.map { $0 + " · " + extra } ?? extra
    }

    // MARK: - Private

    private static func values(_ answers: [FormAnswer]) -> [UUID: FormAnswerValue] {
        Dictionary(answers.map { ($0.questionID, $0.value) }) { first, _ in first }
    }

    /// Each indicator's result for these answers, with the range and the answers that added points. Also the test's.
    static func results(answers: [FormAnswer], form: CustomForm, words: Words) -> [Result] {
        let score = FormScoring.score(form, answers: answers)
        let byQuestion = values(answers)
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
                counted: countedRows(scored.counted, form: form, words: words),
                uncounted: uncountedRows(
                    scored.counted, answers: byQuestion, indicatorID: indicator.id, form: form, words: words
                )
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

    /// What an answer added nothing with: only the questions that could have added to this indicator.
    private static func uncountedRows(
        _ counted: [FormScore.Counted], answers: [UUID: FormAnswerValue], indicatorID: UUID, form: CustomForm,
        words: Words
    ) -> [UncountedRow] {
        let added = Set(counted.map(\.questionID))
        return form.questions.compactMap { question in
            guard !added.contains(question.id),
                  FormScoring.maxPoints(for: indicatorID, in: [question]) > 0 else { return nil }
            return UncountedRow(
                id: question.id, question: question.text,
                answer: answerText(answers[question.id], question: question, words: words)
            )
        }
    }

    private static func comparison(
        response: FormResponse, form: CustomForm, previous: (response: FormResponse, form: CustomForm),
        skipsMissingVersion: Bool, words: Words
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
                wholeTotal: total == item.points ? nil : total,
                rangesChanged: rangesChanged(indicator, from: previous.form.indicator(item.indicatorID))
            )
        }
        let rows = comparedRows(compared, response: response, form: form, previous: previous, words: words)
        let previousIDs = Set(previous.form.questions.map(\.id))
        let currentIDs = Set(form.questions.map(\.id))
        return Comparison(
            date: response.submittedAt, previousID: previous.response.id, previousDate: previous.response.submittedAt,
            previousVersion: previous.response.version, previousIsReviewed: !previous.response.isNew,
            version: response.version, sharedCount: compared.sharedQuestionIDs.count,
            questionCount: form.questions.count, removedCount: previousIDs.subtracting(currentIDs).count,
            hasNewQuestions: !currentIDs.isSubset(of: previousIDs), coversWholeForm: compared.coversWholeForm,
            skipsMissingVersion: skipsMissingVersion, indicators: indicators, rows: rows
        )
    }

    private static func comparedRows(
        _ compared: FormComparison, response: FormResponse, form: CustomForm,
        previous: (response: FormResponse, form: CustomForm), words: Words
    ) -> [ComparedRow] {
        let changed = Set(compared.changedQuestionIDs)
        let now = values(response.answers)
        let before = values(previous.response.answers)
        return compared.sharedQuestionIDs.compactMap { id in
            guard let question = form.question(id) else { return nil }
            let oldQuestion = previous.form.question(id) ?? question
            let isSame = !changed.contains(id)
            // The answer before, in today's words: what differs then is only her rewriting, never the order picked.
            let reworded = isSame && answerText(before[id], question: oldQuestion, words: words)
                != answerText(before[id], question: question, words: words)
            return ComparedRow(
                id: id, question: question.text,
                earlierQuestion: CustomFormRules.trimmed(oldQuestion.text) == CustomFormRules.trimmed(question.text)
                    ? nil : oldQuestion.text,
                before: answerText(before[id], question: oldQuestion, words: words),
                after: answerText(now[id], question: question, words: words), answerReworded: reworded, isSame: isSame
            )
        }
    }

    /// Another start or another name: the answer before read another result then.
    private static func rangesChanged(_ now: FormIndicator, from before: FormIndicator?) -> Bool {
        func scale(_ indicator: FormIndicator) -> [String] {
            FormScoring.sortedRanges(indicator.ranges).map { "\($0.start) \(CustomFormRules.trimmed($0.name))" }
        }
        return before.map { scale($0) != scale(now) } ?? false
    }

    /// The range of `points` on her current ranges, so both sides of a comparison read on the same scale.
    private static func rangeName(_ points: Int, indicator: FormIndicator, words: Words) -> String? {
        let sorted = FormScoring.sortedRanges(indicator.ranges)
        guard let index = FormScoring.rangeIndex(for: points, in: sorted) else { return nil }
        return words.rangeName(sorted[index], index)
    }
}
