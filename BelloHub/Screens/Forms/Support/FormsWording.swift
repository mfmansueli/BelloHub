//
//  FormsWording.swift
//  BelloHub
//

import Foundation

/// The lines the forms screens build from a form (FORMS-A): the summary under a form's name, the line under a
/// question, the ranges of an indicator, the words of a yes/no answer. One owner, so the library, the New form sheet
/// and the builder say the same thing.
enum FormsWording {
    /// The answer types in the order the question editor offers them.
    static let kinds: [FormQuestionKind] = [.text, .singleChoice, .multipleChoice, .number, .yesNo]

    static func kind(_ kind: FormQuestionKind) -> LocalizedStringResource {
        switch kind {
        case .text: LocalizedStringResource("formQuestion.kind.text")
        case .singleChoice: LocalizedStringResource("formQuestion.kind.single")
        case .multipleChoice: LocalizedStringResource("formQuestion.kind.multiple")
        case .number: LocalizedStringResource("formQuestion.kind.number")
        case .yesNo: LocalizedStringResource("formQuestion.kind.yesNo")
        }
    }

    /// "5 questions · with points".
    static func formSummary(_ form: CustomForm, locale: Locale) -> String {
        [questions(form.questions.count), form.scoresPoints ? LocalizedStringResource("forms.row.withPoints") : nil]
            .compactMap(\.self).map { $0.resolved(in: locale) }.joined(separator: " · ")
    }

    /// "5 questions · 6 responses". The answers only when they were counted and there are some: unknown is never zero.
    static func librarySummary(_ form: CustomForm, responses count: Int?, locale: Locale) -> String {
        let answered = count.flatMap { $0 > 0 ? responses($0) : nil }
        return [questions(form.questions.count), answered]
            .compactMap(\.self).map { $0.resolved(in: locale) }.joined(separator: " · ")
    }

    /// "5 questions · adds up points · version 2".
    static func pageSummary(_ form: CustomForm, locale: Locale) -> String {
        let version = form.version
        return [
            questions(form.questions.count),
            form.scoresPoints ? LocalizedStringResource("forms.page.addsPoints") : nil,
            LocalizedStringResource("forms.health.version", defaultValue: "version \(version)")
        ]
        .compactMap(\.self).map { $0.resolved(in: locale) }.joined(separator: " · ")
    }

    static func questions(_ count: Int) -> LocalizedStringResource {
        LocalizedStringResource("forms.row.questions", defaultValue: "\(count) questions")
    }

    /// "2 to see".
    static func toSee(_ count: Int) -> LocalizedStringResource {
        LocalizedStringResource("forms.row.toSee", defaultValue: "\(count) to see")
    }

    /// "1 answer".
    static func responses(_ count: Int) -> LocalizedStringResource {
        LocalizedStringResource("forms.row.responses", defaultValue: "\(count) answers")
    }

    /// "One choice · Required · adds to Hydration": the type, whether it must be answered and, on a points form,
    /// which indicators its answers add to (only "adds points" when the form has one indicator).
    static func questionSummary(_ question: CustomFormQuestion, in form: CustomForm, locale: Locale) -> String {
        var parts = [kind(question.kind).resolved(in: locale)]
        if question.isRequired {
            parts.append(LocalizedStringResource("formBuilder.question.required").resolved(in: locale))
        }
        let counted = countedIndicators(question, in: form)
        if form.indicators.count == 1, !counted.isEmpty {
            parts.append(LocalizedStringResource("formBuilder.question.counts").resolved(in: locale))
        } else if !counted.isEmpty {
            let names = counted.map(\.name).formatted(.list(type: .and).locale(locale))
            parts.append(
                LocalizedStringResource("formBuilder.question.countsIn", defaultValue: "adds to \(names)")
                    .resolved(in: locale)
            )
        }
        return parts.joined(separator: " · ")
    }

    /// The indicators a question's answers give points to, on a form that adds up points.
    static func countedIndicators(_ question: CustomFormQuestion, in form: CustomForm) -> [FormIndicator] {
        guard form.scoresPoints, question.kind.canScore else { return [] }
        return form.indicators.filter { indicator in
            question.options.contains { $0.points(for: indicator.id) > 0 }
        }
    }

    /// "0–3 points", or "8 or more points" for the last range.
    static func rangeBounds(at index: Int, in ranges: [FormRange]) -> LocalizedStringResource? {
        guard let bounds = FormScoring.bounds(ofRangeAt: index, in: ranges) else { return nil }
        let lower = bounds.lower
        guard let upper = bounds.upper else {
            return LocalizedStringResource("formIndicator.range.orMore", defaultValue: "\(lower) or more points")
        }
        return LocalizedStringResource("formIndicator.range.bounds", defaultValue: "\(lower)–\(upper) points")
    }

    /// A range's own name, or "Range 2" while it has none.
    static func rangeName(_ range: FormRange, at index: Int, locale: Locale) -> String {
        let name = range.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard name.isEmpty else { return name }
        let number = index + 1
        return LocalizedStringResource("formIndicator.range.fallback", defaultValue: "Range \(number)")
            .resolved(in: locale)
    }

    /// "From 0 to 10 · 3 ranges": the most the answers can add up to today, and her ranges.
    static func indicatorSummary(_ indicator: FormIndicator, in form: CustomForm, locale: Locale) -> String {
        let ranges = FormScoring.sortedRanges(indicator.ranges)
        let count = ranges.count
        let most = FormScoring.maxPoints(for: indicator.id, in: form.questions)
        return [
            LocalizedStringResource("formBuilder.indicator.span", defaultValue: "From 0 to \(most)"),
            LocalizedStringResource("formBuilder.indicator.ranges", defaultValue: "\(count) ranges")
        ].map { $0.resolved(in: locale) }.joined(separator: " · ")
    }

    /// What to fix on an indicator, under its row and in its editor.
    static func issue(_ problem: FormIssue.IndicatorProblem, maxPoints: Int) -> LocalizedStringResource {
        switch problem {
        case .noName: LocalizedStringResource("formIndicator.issue.noName")
        case .invalidRanges: LocalizedStringResource("formIndicator.issue.invalidRanges")
        case .unreachableRange:
            LocalizedStringResource(
                "formIndicator.issue.unreachable",
                defaultValue: "The answers add up to \(maxPoints) at most. Start this range at \(maxPoints) or less."
            )
        }
    }

    /// What archiving keeps, and the links still open when there are any.
    static func archiveMessage(openLinks: Int) -> LocalizedStringResource {
        guard openLinks > 0 else { return LocalizedStringResource("forms.archive.message") }
        return LocalizedStringResource(
            "forms.archive.messageLinks",
            defaultValue: "The answers stay. The \(openLinks) open links keep working until they expire."
        )
    }

    /// What to fix on a question, under its row and in its editor.
    static func issue(_ problem: FormIssue.QuestionProblem) -> LocalizedStringResource {
        switch problem {
        case .noText: LocalizedStringResource("formQuestion.issue.noText")
        case .tooFewOptions: LocalizedStringResource("formQuestion.issue.tooFewOptions")
        case .repeatedOption: LocalizedStringResource("formQuestion.issue.repeatedOption")
        case .tooManyOptions:
            LocalizedStringResource(
                "formQuestion.issue.tooManyOptions",
                defaultValue: "Up to \(CustomFormRules.maxOptions) answers per question."
            )
        }
    }

    /// "3 to 6 points", each indicator's on a form with several; without points, how many answers changed.
    static func comparisonSummary(_ comparison: FormReviewContent.Comparison, locale: Locale) -> String {
        guard !comparison.indicators.isEmpty else {
            let changed = comparison.changedRows.count
            return LocalizedStringResource(
                "formReview.compare.changedCount", defaultValue: "\(changed) answers changed"
            ).resolved(in: locale)
        }
        return comparison.indicators.map { indicator in
            let before = indicator.previousPoints
            let now = indicator.points
            let points = LocalizedStringResource(
                "formReview.compare.summary", defaultValue: "From \(before) to \(now) points"
            ).resolved(in: locale)
            return comparison.indicators.count > 1 ? "\(indicator.name): \(points)" : points
        }
        .joined(separator: " · ")
    }

    /// The language-dependent pieces of a review or a test.
    static func reviewWords(locale: Locale) -> FormReviewContent.Words {
        FormReviewContent.Words(
            option: { optionText(id: $0, text: $1, locale: locale) },
            number: { $0.formatted(.number.locale(locale)) },
            rangeName: { rangeName($0, at: $1, locale: locale) }
        )
    }

    /// The words of an answer: yes/no answers have none of their own, so they read Yes and No in her language (and
    /// the client's, on the web page).
    static func optionText(id: UUID, text: String, locale: Locale) -> String {
        switch id {
        case FormOption.yesID: LocalizedStringResource("health.answer.yes").resolved(in: locale)
        case FormOption.noID: LocalizedStringResource("health.answer.no").resolved(in: locale)
        default: text
        }
    }
}
