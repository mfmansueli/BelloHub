//
//  ExportBundleBuilder+Forms.swift
//  BelloHub
//

import Foundation

/// M2: her own forms in Export all (every version and the drafts, with options, points and ranges), the links made from
/// them and the answers with her result and her note. Export all is her own copy, so it holds what only she sees; the
/// copy she hands to one client does not (`FormAnswersExport`). Pure, like the builder.
extension ExportBundleBuilder {
    /// One row per version, then one per draft.
    func formsTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let rows = writtenForms(snapshot).map { written -> [String] in
            head(written) + [
                written.form.details, yesNo(written.form.scoresPoints), yesNo(written.isArchived),
                formatters.shortDate(written.isDraft ? written.form.updatedAt : written.form.createdAt)
            ]
        }
        return CSVTable(header: Self.headKeys.map(localized) + [
            "formBuilder.field.details", "formBuilder.points.toggle", "export.csv.formArchived", "export.csv.date"
        ].map(localized), rows: rows)
    }

    /// One row per answer she offers; a question with none (text, number) is one row.
    func formQuestionsTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let rows = writtenForms(snapshot).flatMap { written in
            written.form.questions.flatMap { question -> [[String]] in
                let start = head(written) + [
                    question.text, FormsWording.kind(question.kind).resolved(in: locale),
                    yesNo(question.isRequired)
                ]
                guard !question.options.isEmpty else { return [start + ["", ""]] }
                return question.options.map { option in
                    start + [
                        FormsWording.optionText(id: option.id, text: option.text, locale: locale),
                        points(of: option, in: written.form)
                    ]
                }
            }
        }
        return CSVTable(header: Self.headKeys.map(localized) + [
            "export.csv.question", "formQuestion.field.kind", "formBuilder.question.required", "export.csv.answer",
            "formReview.points.title"
        ].map(localized), rows: rows)
    }

    func formRangesTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let rows = writtenForms(snapshot).flatMap { written in
            written.form.indicators.flatMap { indicator -> [[String]] in
                let ranges = FormScoring.sortedRanges(indicator.ranges)
                return ranges.enumerated().map { index, range in
                    head(written) + [
                        indicator.name,
                        FormsWording.rangeBounds(at: index, in: ranges)?.resolved(in: locale) ?? "",
                        FormsWording.rangeName(range, at: index, locale: locale), range.note
                    ]
                }
            }
        }
        return CSVTable(header: Self.headKeys.map(localized) + [
            "formIndicator.field.name", "formReview.points.title", "formIndicator.range.name", "export.csv.note"
        ].map(localized), rows: rows)
    }

    /// Who each link was made for, which form, where it stands and when: never its address, which is not stored
    /// either. One the server never confirmed is not a link yet and no screen shows it.
    func formLinksTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let names = clientNameIndex(snapshot)
        let links = snapshot.formLinks.filter { !$0.isPending }
            .sorted { ($0.createdAt, $0.id.uuidString) < ($1.createdAt, $1.id.uuidString) }
        let rows = links.map { link -> [String] in
            [
                names[link.clientID] ?? "",
                link.target.isHealth ? localized("formSend.choice.health") : link.title,
                formatters.number(link.target.version),
                FormLinkRules.state(of: link, now: now).title.resolved(in: locale)
            ] + [link.createdAt, link.expiresAt, link.sharedAt, link.answeredAt, link.cancelledAt].map { date in
                date.map(formatters.shortDate) ?? ""
            }
        }
        return CSVTable(header: [
            "export.csv.client", "formSend.form", "export.csv.version", "export.csv.status", "export.csv.date",
            "export.csv.expires", "formLink.step.shared", "formLink.state.answered", "formLink.step.ended"
        ].map(localized), rows: rows)
    }

    /// One row per question of the version the client answered.
    func formAnswersTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let names = clientNameIndex(snapshot)
        let rows = sortedResponses(snapshot).flatMap { response -> [[String]] in
            let start = head(response, names: names, in: snapshot)
            let given = Dictionary(response.answers.map { ($0.questionID, $0.value) }) { first, _ in first }
            return questions(of: response, in: snapshot).map { question in
                start + [question.text, answerText(given[question.id], to: question)]
            }
        }
        return CSVTable(header: Self.responseKeys.map(localized) + [
            "export.csv.question", "export.csv.answer"
        ].map(localized), rows: rows)
    }

    /// One row per answer received: the result by her rules, her note and when she reviewed it.
    func formResultsTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let names = clientNameIndex(snapshot)
        let rows = sortedResponses(snapshot).map { response -> [String] in
            head(response, names: names, in: snapshot) + [
                result(of: response, in: snapshot), response.note ?? "",
                response.reviewedAt.map(formatters.shortDate) ?? ""
            ]
        }
        return CSVTable(header: Self.responseKeys.map(localized) + [
            "export.csv.result", "formReview.note.title", "clientRecord.timeline.reviewed"
        ].map(localized), rows: rows)
    }

    func formEntries(_ snapshot: ExportSnapshot) -> [ExportEntry] {
        [
            ExportEntry(name: "forms.csv", data: formsTable(snapshot).data),
            ExportEntry(name: "form_questions.csv", data: formQuestionsTable(snapshot).data),
            ExportEntry(name: "form_ranges.csv", data: formRangesTable(snapshot).data),
            ExportEntry(name: "form_links.csv", data: formLinksTable(snapshot).data),
            ExportEntry(name: "form_answers.csv", data: formAnswersTable(snapshot).data),
            ExportEntry(name: "form_results.csv", data: formResultsTable(snapshot).data)
        ]
    }

    // MARK: - Rows

    private struct WrittenForm {
        let form: CustomForm
        let isDraft: Bool
        let isArchived: Bool
    }

    private static let headKeys: [String.LocalizationValue] = [
        "formSend.form", "export.csv.version", "forms.draft.badge"
    ]
    private static let responseKeys: [String.LocalizationValue] = [
        "export.csv.client", "formSend.form", "export.csv.version", "export.csv.date"
    ]

    /// Her forms in the library's order, each with its versions, then the drafts, the latest first.
    private func writtenForms(_ snapshot: ExportSnapshot) -> [WrittenForm] {
        let saved = CustomFormRules.currentVersions(of: snapshot.customForms).flatMap { current in
            snapshot.customForms.filter { $0.formID == current.formID }.sorted { $0.version < $1.version }
                .map { WrittenForm(form: $0, isDraft: false, isArchived: current.isArchived) }
        }
        let drafts = snapshot.formDrafts
            .sorted { ($0.updatedAt, $0.id.uuidString) > ($1.updatedAt, $1.id.uuidString) }
            .map { draft -> WrittenForm in
                var form = draft.formAsWritten
                form.updatedAt = draft.updatedAt
                return WrittenForm(form: form, isDraft: true, isArchived: false)
            }
        return saved + drafts
    }

    private func head(_ written: WrittenForm) -> [String] {
        let title = CustomFormRules.trimmed(written.form.title)
        return [
            title.isEmpty ? localized("forms.draft.untitled") : title, formatters.number(written.form.version),
            yesNo(written.isDraft)
        ]
    }

    private func head(_ response: FormResponse, names: [UUID: String], in snapshot: ExportSnapshot) -> [String] {
        [
            names[response.clientID] ?? "", formTitle(of: response, in: snapshot),
            formatters.number(response.version), formatters.shortDate(response.submittedAt)
        ]
    }

    /// The title of the version the client answered, or of the form as it is now when that version is not here.
    func formTitle(of response: FormResponse, in snapshot: ExportSnapshot) -> String {
        let form = CustomFormRules.version(response.version, of: response.formID, in: snapshot.customForms)
            ?? CustomFormRules.currentVersions(of: snapshot.customForms).first { $0.formID == response.formID }
        return form?.title ?? ""
    }

    private func sortedResponses(_ snapshot: ExportSnapshot) -> [FormResponse] {
        snapshot.formResponses.sorted { ($0.submittedAt, $0.id.uuidString) < ($1.submittedAt, $1.id.uuidString) }
    }

    /// The version's questions. When that version is not here (a copy still arriving from iCloud), each answered
    /// question as another version has it, so what the client wrote is never left out.
    private func questions(of response: FormResponse, in snapshot: ExportSnapshot) -> [CustomFormQuestion] {
        if let form = CustomFormRules.version(response.version, of: response.formID, in: snapshot.customForms) {
            return form.questions
        }
        let known = snapshot.customForms.filter { $0.formID == response.formID }
            .sorted { $0.version > $1.version }.flatMap(\.questions)
        return response.answers.map { answer in
            known.first { $0.id == answer.questionID }
                ?? CustomFormQuestion(id: answer.questionID, text: "", kind: .text)
        }
    }

    // MARK: - Words

    /// "Total: 2; Hydration: 1".
    private func points(of option: FormOption, in form: CustomForm) -> String {
        form.indicators.compactMap { indicator in
            let points = option.points(for: indicator.id)
            return points > 0 ? "\(indicator.name): \(formatters.number(points))" : nil
        }
        .joined(separator: "; ")
    }

    private func answerText(_ value: FormAnswerValue?, to question: CustomFormQuestion) -> String {
        FormsWording.answer(
            value, to: question, option: { FormsWording.optionText(id: $0, text: $1, locale: locale) },
            number: { $0.formatted(.number.locale(locale)) }
        ) ?? localized("formReview.noAnswer")
    }

    /// "Total: 5 of 8 points, Medium", each indicator's; nothing on a form that adds no points.
    private func result(of response: FormResponse, in snapshot: ExportSnapshot) -> String {
        guard let form = CustomFormRules.version(response.version, of: response.formID, in: snapshot.customForms),
              form.scoresPoints else { return "" }
        return FormScoring.score(form, answers: response.answers).indicators.compactMap { scored in
            guard let indicator = form.indicator(scored.indicatorID) else { return nil }
            let points = scored.points
            let most = scored.maxPoints
            let sum = LocalizedStringResource("formAnswers.points", defaultValue: "\(points) of \(most) points")
                .resolved(in: locale)
            guard let range = scored.range, let index = scored.rangeIndex else { return "\(indicator.name): \(sum)" }
            return "\(indicator.name): \(sum), \(FormsWording.rangeName(range, at: index, locale: locale))"
        }
        .joined(separator: "; ")
    }

    private func yesNo(_ value: Bool) -> String {
        localized(value ? "export.csv.yes" : "export.csv.no")
    }
}
