//
//  FormResponseRules.swift
//  BelloHub
//

import Foundation

/// What of a sealed answer is kept (D132), with no IO. The browser is not trusted to send only what the version asks:
/// an answer is kept only for a question of that version, in the shape of its kind, with option ids the question
/// has. Anything else is dropped, never guessed.
enum FormResponseRules {
    /// The longest free text kept for one answer (a page that sends more is cut, not refused).
    static let textLimit = 2_000

    static func kept(_ answers: [FormAnswer], for form: CustomForm) -> [FormAnswer] {
        var seen: Set<UUID> = []
        return answers.compactMap { answer in
            guard seen.insert(answer.questionID).inserted,
                  let question = form.questions.first(where: { $0.id == answer.questionID }),
                  let value = kept(answer.value, for: question)
            else { return nil }
            return FormAnswer(questionID: answer.questionID, value: value)
        }
    }

    /// Every required question has a kept answer. The page blocks sending without them; an answer that still lacks
    /// one is kept anyway (it is hers to read), and this only tells the review it is incomplete.
    static func isComplete(_ answers: [FormAnswer], for form: CustomForm) -> Bool {
        let answered = Set(answers.map(\.questionID))
        return form.questions.allSatisfy { !$0.isRequired || answered.contains($0.id) }
    }

    private static func kept(_ value: FormAnswerValue, for question: CustomFormQuestion) -> FormAnswerValue? {
        switch (question.kind, value) {
        case (.text, .text(let text)):
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? nil : .text(String(trimmed.prefix(textLimit)))
        case (.number, .number(let number)):
            return number.isFinite ? .number(number) : nil
        case (.singleChoice, .choices(let ids)), (.yesNo, .choices(let ids)):
            guard ids.count == 1, let id = ids.first, optionIDs(of: question).contains(id) else { return nil }
            return .choices([id])
        case (.multipleChoice, .choices(let ids)):
            let known = optionIDs(of: question)
            var unique: [UUID] = []
            for id in ids where known.contains(id) && !unique.contains(id) { unique.append(id) }
            return unique.isEmpty ? nil : .choices(unique)
        case (.signature, .signature(let answer)):
            // A signature step (C5) keeps the name and the drawing it came with; this was dropped before P4 found it.
            let name = answer.name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty, answer.image != nil else { return nil }
            return .signature(FormSignatureAnswer(
                name: String(name.prefix(FormSignatureAnswer.maxNameCharacters)), png: answer.png,
                textHash: answer.textHash
            ))
        default:
            return nil
        }
    }

    private static func optionIDs(of question: CustomFormQuestion) -> Set<UUID> {
        question.kind == .yesNo ? [FormOption.yesID, FormOption.noID] : Set(question.options.map(\.id))
    }
}
