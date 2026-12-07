//
//  FormScoring.swift
//  BelloHub
//

import Foundation

/// The scoring engine of her forms, with no IO: the points of a set of answers per indicator, the range they land in,
/// the answers that counted, the most an indicator can reach, and the comparison of two answers on the questions
/// both versions share. One owner for each rule; the builder, the review and the tests all call these.
///
/// Rules: a single choice or yes/no counts its one picked answer; a multiple choice counts every picked answer; text
/// and number never count. An answer id the version does not know counts nothing. Values are whole numbers, 0 or
/// more, so points never go below zero.
enum FormScoring {
    // MARK: - Score

    /// The result of `answers` on `form`, per indicator. `questionIDs` limits the count to those questions (the
    /// comparison uses it). Empty when the form does not score points.
    static func score(
        _ form: CustomForm, answers: [FormAnswer], questionIDs: Set<UUID>? = nil
    ) -> FormScore {
        guard form.scoresPoints else { return FormScore(indicators: []) }
        let questions = form.questions.filter { questionIDs?.contains($0.id) ?? true }
        let byQuestion = Dictionary(answers.map { ($0.questionID, $0.value) }) { first, _ in first }
        let indicators = form.indicators.map { indicator in
            var counted: [FormScore.Counted] = []
            for question in questions {
                for optionID in pickedOptionIDs(question, answer: byQuestion[question.id]) {
                    guard let option = question.option(optionID) else { continue }
                    let points = option.points(for: indicator.id)
                    if points > 0 {
                        counted.append(FormScore.Counted(questionID: question.id, optionID: optionID, points: points))
                    }
                }
            }
            let points = counted.reduce(0) { $0 + $1.points }
            let index = rangeIndex(for: points, in: indicator.ranges)
            return FormScore.Indicator(
                indicatorID: indicator.id, points: points,
                maxPoints: maxPoints(for: indicator.id, in: questions),
                range: index.map { sortedRanges(indicator.ranges)[$0] }, rangeIndex: index, counted: counted
            )
        }
        return FormScore(indicators: indicators)
    }

    /// The options an answer picks that count: the first for a single choice or yes/no, each once for a multiple
    /// choice, none for text or number or a kind mismatch.
    static func pickedOptionIDs(_ question: CustomFormQuestion, answer: FormAnswerValue?) -> [UUID] {
        guard question.kind.canScore, let answer else { return [] }
        let known = answer.choiceIDs.filter { question.option($0) != nil }
        var seen = Set<UUID>()
        let unique = known.filter { seen.insert($0).inserted }
        return question.kind == .multipleChoice ? unique : Array(unique.prefix(1))
    }

    /// The most `questions` can add to one indicator: the highest answer of each single choice or yes/no, every
    /// answer of each multiple choice. "Today the answers add up to at most N points."
    static func maxPoints(for indicatorID: UUID, in questions: [CustomFormQuestion]) -> Int {
        questions.reduce(0) { total, question in
            guard question.kind.canScore else { return total }
            let values = question.options.map { $0.points(for: indicatorID) }
            let most = question.kind == .multipleChoice ? values.reduce(0, +) : (values.max() ?? 0)
            return total + most
        }
    }

    /// Every total `questions` can give one indicator: one answer of each single choice or yes/no, any answers of each
    /// multiple choice, and none of an optional question. Nil when there are more than `limit` (then nothing is said
    /// about them).
    static func possiblePoints(
        for indicatorID: UUID, in questions: [CustomFormQuestion], limit: Int = 5_000
    ) -> Set<Int>? {
        var totals: Set<Int> = [0]
        for question in questions where question.kind.canScore {
            let values = question.options.map { $0.points(for: indicatorID) }
            var adds: Set<Int> = []
            if question.kind == .multipleChoice {
                for value in values {
                    adds.formUnion(adds.map { $0 + value })
                    adds.insert(value)
                    guard adds.count <= limit else { return nil }
                }
            } else {
                adds = Set(values)
            }
            if !question.isRequired || adds.isEmpty { adds.insert(0) }
            var next: Set<Int> = []
            for total in totals {
                next.formUnion(adds.map { $0 + total })
                guard next.count <= limit else { return nil }
            }
            totals = next
        }
        return totals
    }

    // MARK: - Ranges

    /// The position of the range `points` land in: the last range whose start is at most the points. Ranges are
    /// read sorted by start, so a range list saved out of order still answers the same.
    static func rangeIndex(for points: Int, in ranges: [FormRange]) -> Int? {
        let sorted = sortedRanges(ranges)
        guard !sorted.isEmpty else { return nil }
        return sorted.lastIndex { $0.start <= points } ?? 0
    }

    /// The points a range covers: from its start to the next range's start minus one; `upper` is nil for the last
    /// one ("or more").
    static func bounds(ofRangeAt index: Int, in ranges: [FormRange]) -> (lower: Int, upper: Int?)? {
        let sorted = sortedRanges(ranges)
        guard sorted.indices.contains(index) else { return nil }
        let upper = index + 1 < sorted.count ? sorted[index + 1].start - 1 : nil
        return (sorted[index].start, upper)
    }

    static func sortedRanges(_ ranges: [FormRange]) -> [FormRange] {
        ranges.enumerated().sorted { ($0.element.start, $0.offset) < ($1.element.start, $1.offset) }.map(\.element)
    }

    // MARK: - Comparison

    /// The questions two versions share for comparing: the same question id, the same kind, and the same answers
    /// with the same values on every indicator both have. The words may differ (she fixed a typo); a changed value
    /// would make the same answer count differently, so that question is left out.
    static func sharedQuestionIDs(_ current: CustomForm, _ previous: CustomForm) -> [UUID] {
        let indicators = Set(current.indicators.map(\.id)).intersection(previous.indicators.map(\.id))
        return current.questions.compactMap { question in
            guard let other = previous.question(question.id), other.kind == question.kind,
                  question.options.map(\.id).sorted(by: uuidOrder) == other.options.map(\.id).sorted(by: uuidOrder)
            else { return nil }
            let sameValues = question.options.allSatisfy { option in
                guard let otherOption = other.option(option.id) else { return false }
                return indicators.allSatisfy { option.points(for: $0) == otherOption.points(for: $0) }
            }
            return sameValues ? question.id : nil
        }
    }

    /// The current answers next to the previous ones, on the shared questions only. Nil when the two share no
    /// question (nothing to compare) or belong to different forms.
    static func compare(
        current: CustomForm, answers: [FormAnswer], previous: CustomForm, previousAnswers: [FormAnswer]
    ) -> FormComparison? {
        guard current.formID == previous.formID else { return nil }
        let shared = sharedQuestionIDs(current, previous)
        guard !shared.isEmpty else { return nil }
        let sharedSet = Set(shared)
        let now = score(current, answers: answers, questionIDs: sharedSet)
        let before = score(previous, answers: previousAnswers, questionIDs: sharedSet)
        let indicators: [FormComparison.Indicator] = now.indicators.compactMap { indicator in
            guard let old = before.indicator(indicator.indicatorID) else { return nil }
            return FormComparison.Indicator(
                indicatorID: indicator.indicatorID, points: indicator.points, previousPoints: old.points,
                maxPoints: indicator.maxPoints
            )
        }
        let currentByQuestion = Dictionary(answers.map { ($0.questionID, $0.value) }) { first, _ in first }
        let previousByQuestion = Dictionary(previousAnswers.map { ($0.questionID, $0.value) }) { first, _ in first }
        let changed = shared.filter { id in
            normalized(currentByQuestion[id]) != normalized(previousByQuestion[id])
        }
        let coversWholeForm = shared.count == current.questions.count && shared.count == previous.questions.count
        return FormComparison(
            sharedQuestionIDs: shared, changedQuestionIDs: changed, indicators: indicators,
            coversWholeForm: coversWholeForm
        )
    }

    // MARK: - Private

    private static func uuidOrder(_ lhs: UUID, _ rhs: UUID) -> Bool { lhs.uuidString < rhs.uuidString }

    /// The same picks in another order, or text with other outer spaces, is the same answer.
    private static func normalized(_ value: FormAnswerValue?) -> FormAnswerValue? {
        switch value {
        case .choices(let ids): .choices(Array(Set(ids)).sorted(by: uuidOrder))
        case .text(let text):
            text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? nil : .text(text.trimmingCharacters(in: .whitespacesAndNewlines))
        case .number, .signature, nil: value
        }
    }
}
