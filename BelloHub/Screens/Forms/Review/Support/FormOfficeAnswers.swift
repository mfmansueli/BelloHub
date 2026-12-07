//
//  FormOfficeAnswers.swift
//  BelloHub
//

import Foundation

/// Her own block of a form ("For office use", "Preenchimento profissional"; form import fidelity C6, D214), filled in
/// on the client's answer: which questions it has, what she wrote, and what is kept. Pure. The client never sees these
/// questions (`PublicForm` leaves them out) and never receives what she writes.
enum FormOfficeAnswers {
    /// The longest text kept for one line of her block.
    static let maxTextLength = 2_000

    /// The questions only she fills, in the form's order.
    static func questions(of form: CustomForm) -> [CustomFormQuestion] {
        form.questions.filter { $0.isForProfessional && $0.kind.isQuestion }
    }

    /// What is stored, by question, to fill the fields with.
    static func values(of response: FormResponse) -> [UUID: FormAnswerValue] {
        let stored = (response.officeAnswers ?? []).map { ($0.questionID, $0.value) }
        return Dictionary(stored, uniquingKeysWith: { _, last in last })
    }

    /// The answers to store: one per question of her block that has something, in the form's order; blank text and
    /// no choice are nothing, and a choice keeps only the question's options.
    static func answers(_ values: [UUID: FormAnswerValue], questions: [CustomFormQuestion]) -> [FormAnswer] {
        questions.compactMap { question in
            guard let value = values[question.id], let kept = kept(value, for: question) else { return nil }
            return FormAnswer(questionID: question.id, value: kept)
        }
    }

    /// Whether what she has now differs from what is stored, by what would be kept.
    static func differs(_ values: [UUID: FormAnswerValue], from response: FormResponse,
                        questions: [CustomFormQuestion]) -> Bool {
        answers(values, questions: questions) != answers(Self.values(of: response), questions: questions)
    }

    private static func kept(_ value: FormAnswerValue, for question: CustomFormQuestion) -> FormAnswerValue? {
        switch value {
        case .text(let text):
            let trimmed = String(text.trimmingCharacters(in: .whitespacesAndNewlines).prefix(maxTextLength))
            return trimmed.isEmpty ? nil : .text(trimmed)
        case .choices(let ids):
            let known = Set(question.options.map(\.id))
            let chosen = ids.filter(known.contains)
            return chosen.isEmpty ? nil : .choices(chosen)
        case .number, .signature:
            return nil
        }
    }
}
