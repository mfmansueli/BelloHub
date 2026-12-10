//
//  PublicForm.swift
//  BelloHub
//

import Foundation

/// What the client's page receives for one version of one of her forms: the title, the description, the questions
/// and the words of their answers. **Never** values, indicators, ranges or results: the client only answers, and
/// points and results are seen only by the professional (D121). The type has no field that could carry them, so a
/// change that tries has to change this file (and `PublicFormTests` pins the JSON keys).
///
/// FORMS-B publishes it and the page sends the answers back sealed (`FormAnswer`, option ids). A yes/no question
/// carries the fixed option ids `FormOption.yesID` / `noID` with empty text: the page says "Yes" and "No" in
/// the client's language.
struct PublicForm: Hashable, Codable, Sendable {
    struct Option: Hashable, Codable, Sendable {
        let id: UUID
        let text: String
    }

    struct Question: Hashable, Codable, Sendable {
        let id: UUID
        let text: String
        let kind: FormQuestionKind
        let isRequired: Bool
        let options: [Option]
        /// Only on a photo request (D188): purpose, how many, tips. Absent from the JSON otherwise.
        let photo: FormPhotoRequest?
        /// Only on a file request: how many.
        let file: FormFileRequest?
        /// Only on a section heading: its level (form import fidelity, C1).
        let section: FormSectionHeading?
        /// Only on a text question: long, date, phone or e-mail (C3).
        let input: FormTextInput?
        /// Only on a choice that takes a few words of details (C3); absent rather than false.
        let asksDetails: Bool?
    }

    let formID: UUID
    let version: Int
    let title: String
    let details: String
    let questions: [Question]

    init(_ form: CustomForm) {
        formID = form.formID
        version = form.version
        title = form.title
        details = form.details
        // Her own fields ("For office use", C6) never reach the client's page.
        questions = form.questions.filter { !$0.isForProfessional }.map { original in
            let question = FormRequestRules.normalized(original)
            return Question(
                id: question.id, text: question.text, kind: question.kind,
                isRequired: question.kind.isSection ? false : question.isRequired,
                options: question.kind.hasOptions ? question.options.map { Option(id: $0.id, text: $0.text) } : [],
                photo: question.photo, file: question.file, section: question.section,
                input: question.input, asksDetails: question.asksDetails ? true : nil
            )
        }
    }
}
