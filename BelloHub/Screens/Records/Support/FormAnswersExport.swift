//
//  FormAnswersExport.swift
//  BelloHub
//

import Foundation

/// The answers a client sent to her own forms, as sections of the record export (FORMS-C, D133): one section per
/// answer, newest first, headed "<form> · answered <date>", each question of the version the client saw with what
/// the client answered. Her results and her notes stay out: the export goes to the client or to another health
/// professional, and points and ranges are only for her (D121). Export is never locked when Pro ends. Pure.
enum FormAnswersExport {
    static func sections(
        _ responses: [FormResponse], forms: [CustomForm], words: FormReviewContent.Words,
        heading: (_ title: String, _ date: Date) -> String, noAnswer: String
    ) -> [RecordExportDocument.Section] {
        responses.sorted { ($0.submittedAt, $0.id.uuidString) > ($1.submittedAt, $1.id.uuidString) }
            .compactMap { response in
                guard let form = CustomFormRules.version(response.version, of: response.formID, in: forms) else {
                    return nil
                }
                let content = FormReviewContent.make(response: response, form: form, previous: nil, words: words)
                return RecordExportDocument.Section(
                    heading: heading(form.title, response.submittedAt),
                    items: content.answers.map { .line(label: $0.question, value: $0.answer ?? noAnswer) }
                )
            }
    }
}
