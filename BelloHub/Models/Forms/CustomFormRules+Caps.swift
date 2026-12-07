//
//  CustomFormRules+Caps.swift
//  BelloHub
//

import Foundation

/// The caps of a published form (form import fidelity, C9), with no IO: what a question's words may hold, what counts
/// as a question, and how big the published form is. The server's `FORM` holds the same numbers; the builder and the
/// import keep her inside them, so the server never refuses a form she made.
extension CustomFormRules {
    static let maxSections = 60
    static let maxSignatures = 2
    /// The words of a signature step (`FORM.signatureTextChars`).
    static let signatureLimit = 4000
    /// The published form as JSON (`FORM.wireBytes`).
    static let maxPublishedBytes = 512 * 1024

    /// The most characters the words of a question of this kind may have (UTF-16 units, as the server counts).
    static func textLimit(of kind: FormQuestionKind) -> Int {
        kind == .signature ? signatureLimit : questionLimit
    }

    /// The questions of a form, without its section headings: what "12 questions" counts and the cap applies to.
    static func questionCount(_ questions: [CustomFormQuestion]) -> Int {
        questions.filter { $0.kind.isQuestion }.count
    }

    /// The bytes the form takes once published, as the server measures it (UTF-8 JSON of `PublicForm`).
    static func publishedBytes(_ form: CustomForm) -> Int {
        (try? JSONEncoder().encode(PublicForm(form)).count) ?? 0
    }

    /// What the size of the form stops: no question, too many questions, sections or signatures, or too big once
    /// published (measured only when the counts are within the caps).
    static func sizeIssues(_ form: CustomForm) -> [FormIssue] {
        var issues: [FormIssue] = []
        let questions = questionCount(form.questions)
        if questions == 0 { issues.append(.noQuestions) }
        if questions > maxQuestions { issues.append(.tooManyQuestions) }
        if form.questions.count - questions > maxSections { issues.append(.tooManySections) }
        if form.questions.filter({ $0.kind == .signature }).count > maxSignatures { issues.append(.tooManySignatures) }
        if issues.isEmpty, publishedBytes(form) > maxPublishedBytes { issues.append(.tooLarge) }
        return issues
    }
}
