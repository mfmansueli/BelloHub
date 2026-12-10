//
//  FormsWording.swift
//  BelloHub
//

import Foundation

/// The lines built from a form (FORMS-A): the summary under a form's name, the line under a question, the ranges of an
/// indicator, the words of an answer. One owner, so the library, the builder, the review and the export say the same.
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
        case .photoRequest: LocalizedStringResource("formQuestion.kind.photo")
        case .fileRequest: LocalizedStringResource("formQuestion.kind.file")
        case .section: LocalizedStringResource("formQuestion.kind.section")
        case .signature: LocalizedStringResource("formQuestion.kind.signature")
        }
    }

    /// "5 questions · with points".
    static func formSummary(_ form: CustomForm, locale: Locale) -> String {
        let points = form.scoresPoints ? LocalizedStringResource("forms.row.withPoints") : nil
        return [questions(CustomFormRules.questionCount(form.questions)), points]
            .compactMap(\.self).map { $0.resolved(in: locale) }.joined(separator: " · ")
    }

    /// "5 questions · 6 responses". The answers only when they were counted and there are some: unknown is never zero.
    static func librarySummary(_ form: CustomForm, responses count: Int?, locale: Locale) -> String {
        let answered = count.flatMap { $0 > 0 ? responses($0) : nil }
        if form.kind == .consent { return consentSummary(form, locale: locale) }
        return [questions(CustomFormRules.questionCount(form.questions)), answered]
            .compactMap(\.self).map { $0.resolved(in: locale) }.joined(separator: " · ")
    }

    /// "5 questions · adds up points · version 2".
    static func pageSummary(_ form: CustomForm, locale: Locale) -> String {
        let version = form.version
        if form.kind == .consent {
            let versionWords = LocalizedStringResource("forms.health.version", defaultValue: "version \(version)")
            return consentSummary(form, locale: locale) + " · " + versionWords.resolved(in: locale)
        }
        return [
            questions(form.questions.count),
            form.scoresPoints ? LocalizedStringResource("forms.page.addsPoints") : nil,
            LocalizedStringResource("forms.health.version", defaultValue: "version \(version)")
        ]
        .compactMap(\.self).map { $0.resolved(in: locale) }.joined(separator: " · ")
    }

    /// A consent by link (D188 G): "Signed by link · with a selfie".
    static func consentSummary(_ form: CustomForm, locale: Locale) -> String {
        [
            LocalizedStringResource("forms.consent.summary"),
            form.consent?.asksSelfie == true ? LocalizedStringResource("forms.consent.withSelfie") : nil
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

    /// "One choice · required · adds to Hydration": the type, whether it must be answered and, on a points form,
    /// which indicators its answers add to (only "with points" when the form has one indicator).
    static func questionSummary(_ question: CustomFormQuestion, in form: CustomForm, locale: Locale) -> String {
        var parts = [kind(question.kind).resolved(in: locale)]
        if question.isRequired {
            parts.append(LocalizedStringResource("formBuilder.question.requiredPart").resolved(in: locale))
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

    /// What she should know about an indicator, under its row and in its editor. Nothing is stopped by it.
    static func caution(_ caution: FormIssue.Caution) -> LocalizedStringResource {
        switch caution {
        case .noPoints: LocalizedStringResource("formIndicator.caution.noPoints")
        case .emptyRange: LocalizedStringResource("formIndicator.caution.emptyRange")
        }
    }

    /// What to fix on a question, under its row and in its editor.
    static func issue(_ problem: FormIssue.QuestionProblem) -> LocalizedStringResource {
        switch problem {
        case .noText: LocalizedStringResource("formQuestion.issue.noText")
        case .tooFewOptions: LocalizedStringResource("formQuestion.issue.tooFewOptions")
        case .repeatedOption: LocalizedStringResource("formQuestion.issue.repeatedOption")
        case .tooLong:
            LocalizedStringResource(
                "formQuestion.issue.tooLong",
                defaultValue: "Up to \(CustomFormRules.questionLimit) characters. Split it into two questions."
            )
        case .optionTooLong:
            LocalizedStringResource(
                "formQuestion.issue.optionTooLong",
                defaultValue: "Up to \(CustomFormRules.optionLimit) characters per answer."
            )
        case .tooManyOptions:
            LocalizedStringResource(
                "formQuestion.issue.tooManyOptions",
                defaultValue: "Up to \(CustomFormRules.maxOptions) answers per question."
            )
        }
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

    /// What was answered, in words: her options (or yes and no), a typed number, or the text; nil when left blank. A
    /// choice answer names each option once, in the order it was picked.
    static func answer(
        _ value: FormAnswerValue?, to question: CustomFormQuestion, option: (_ id: UUID, _ text: String) -> String,
        number: (Double) -> String
    ) -> String? {
        switch value {
        case .text(let text):
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? nil : trimmed
        case .number(let typed):
            return number(typed)
        case .signature(let signature):
            let name = signature.name.trimmingCharacters(in: .whitespacesAndNewlines)
            return name.isEmpty ? nil : name
        case .choices(let ids):
            var seen = Set<UUID>()
            let names = ids.filter { seen.insert($0).inserted }.compactMap { id in
                question.option(id).map { option($0.id, $0.text) }
            }
            return names.isEmpty ? nil : names.joined(separator: ", ")
        case nil:
            return nil
        }
    }
}
