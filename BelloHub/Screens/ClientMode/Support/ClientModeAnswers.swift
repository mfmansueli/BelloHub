//
//  ClientModeAnswers.swift
//  BelloHub
//

import Foundation

/// What the client answered to one of her forms in client mode (F9b to F9d): words, choices, photos, files and
/// signatures, in memory only until the last question files them in her vault. Read with the same rules as an answer by
/// link (`FormResponseRules.kept`), so an answer in person and one by link look the same in her record.
struct ClientModeAnswers: Equatable, Sendable {
    var texts: [UUID: String] = [:]
    var choices: [UUID: [UUID]] = [:]
    /// The photos of each photo request, by place (0 is "Photo 1"), already through the photo pipeline.
    var photos: [UUID: [Int: PhotoData]] = [:]
    /// The files of each file request, in the order she added them, already prepared as her record keeps them.
    var files: [UUID: [ConsentDocument]] = [:]
    var signatures: [UUID: ClientModeSignature] = [:]

    func text(of question: PublicForm.Question) -> String { texts[question.id] ?? "" }

    func isPicked(_ optionID: UUID, in question: PublicForm.Question) -> Bool {
        choices[question.id]?.contains(optionID) ?? false
    }

    /// A tap on an answer: single and yes/no keep the one chosen, multiple turns it on or off.
    mutating func pick(_ optionID: UUID, in question: PublicForm.Question) {
        var picked = choices[question.id] ?? []
        if question.kind != .multipleChoice {
            picked = [optionID]
        } else if let index = picked.firstIndex(of: optionID) {
            picked.remove(at: index)
        } else {
            picked.append(optionID)
        }
        choices[question.id] = picked
    }

    /// Photos and files a request has now.
    func itemCount(of question: PublicForm.Question) -> Int {
        switch question.kind {
        case .photoRequest: photos[question.id]?.count ?? 0
        case .fileRequest: files[question.id]?.count ?? 0
        default: 0
        }
    }

    /// The answer as it is kept: nil when there is none (an empty text, nothing picked, a signature not finished).
    func value(of question: PublicForm.Question, locale: Locale) -> FormAnswerValue? {
        switch question.kind {
        case .text:
            let words = trimmed(text(of: question))
            return words.isEmpty ? nil : .text(words)
        case .number:
            return FormNumberReader.read(trimmed(text(of: question)), locale: locale).map { .number($0) }
        case .singleChoice, .multipleChoice, .yesNo:
            let picked = choices[question.id] ?? []
            let known = question.options.map(\.id).filter(picked.contains)
            return known.isEmpty ? nil : .choices(known)
        case .signature:
            guard let signature = signatures[question.id], let drawing = signature.drawing else { return nil }
            let name = trimmed(signature.name)
            guard !name.isEmpty else { return nil }
            return .signature(FormSignatureAnswer(
                name: String(name.prefix(FormSignatureAnswer.maxNameCharacters)), png: drawing.base64EncodedString(),
                textHash: ConsentTextHash.hash(of: question.text)
            ))
        case .photoRequest, .fileRequest, .section:
            return nil
        }
    }

    /// Every answer given, as the vault keeps them for `form`.
    func formAnswers(of page: PublicForm, form: CustomForm, locale: Locale) -> [FormAnswer] {
        let written = page.questions.compactMap { question in
            value(of: question, locale: locale).map { FormAnswer(questionID: question.id, value: $0) }
        }
        return FormResponseRules.kept(written, for: form)
    }

    private func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
