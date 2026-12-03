//
//  FormTestRun.swift
//  BelloHub
//

import Foundation

/// A try at answering one of her forms as the client would: the questions come from the same public form the page
/// shows, the same rules stop "Continue", and the answers are read and scored with the code that reads the real ones.
/// Only in memory: it is never a response, a count, a write or a request.
struct FormTestRun: Equatable, Sendable {
    /// Why "Continue" does not move on, the same two as the page.
    enum Problem: Equatable, Sendable {
        case required
        case number
    }

    let form: CustomForm
    let page: PublicForm
    private(set) var index = 0
    private(set) var hasEnded = false
    /// Set when she tried to go on; answering clears it.
    private(set) var problem: Problem?
    private(set) var texts: [UUID: String] = [:]
    private(set) var choices: [UUID: [UUID]] = [:]

    init(form: CustomForm) {
        self.form = form
        page = PublicForm(form)
    }

    var question: PublicForm.Question? {
        page.questions.indices.contains(index) ? page.questions[index] : nil
    }

    var isFirst: Bool { index == 0 }

    func text(of question: PublicForm.Question) -> String { texts[question.id] ?? "" }

    func isPicked(_ optionID: UUID, in question: PublicForm.Question) -> Bool {
        choices[question.id]?.contains(optionID) ?? false
    }

    // MARK: - Answering

    mutating func write(_ text: String, for question: PublicForm.Question) {
        texts[question.id] = text
        problem = nil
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
        problem = nil
    }

    /// The next question, or the end after the last one; stays and says why when the answer is missing.
    mutating func goOn(locale: Locale) {
        guard let question else { return }
        problem = problem(of: question, locale: locale)
        guard problem == nil else { return }
        if index + 1 < page.questions.count {
            index += 1
        } else {
            hasEnded = true
        }
    }

    mutating func goBack() {
        problem = nil
        if hasEnded {
            hasEnded = false
        } else if index > 0 {
            index -= 1
        }
    }

    mutating func restart() {
        self = FormTestRun(form: form)
    }

    // MARK: - Reading

    /// What the page would seal, as the iPhone would keep it.
    func answers(locale: Locale) -> [FormAnswer] {
        let written = page.questions.compactMap { question in
            value(of: question, locale: locale).map { FormAnswer(questionID: question.id, value: $0) }
        }
        return FormResponseRules.kept(written, for: form)
    }

    func problem(of question: PublicForm.Question, locale: Locale) -> Problem? {
        let value = value(of: question, locale: locale)
        if question.kind == .number, value == nil, !trimmed(question).isEmpty { return .number }
        return question.isRequired && value == nil ? .required : nil
    }

    // MARK: - Private

    private func trimmed(_ question: PublicForm.Question) -> String {
        text(of: question).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func value(of question: PublicForm.Question, locale: Locale) -> FormAnswerValue? {
        switch question.kind {
        case .text:
            let words = trimmed(question)
            return words.isEmpty ? nil : .text(words)
        case .number:
            return Self.number(trimmed(question), locale: locale).map { .number($0) }
        case .singleChoice, .multipleChoice, .yesNo:
            let picked = choices[question.id] ?? []
            let known = question.options.map(\.id).filter(picked.contains)
            return known.isEmpty ? nil : .choices(known)
        }
    }

    /// A number as typed in her language, with the minus the page also takes.
    private static func number(_ text: String, locale: Locale) -> Double? {
        let isNegative = text.hasPrefix("-") || text.hasPrefix("\u{2212}")
        guard let amount = PriceInput(isNegative ? String(text.dropFirst()) : text, locale: locale).amount else {
            return nil
        }
        let value = NSDecimalNumber(decimal: amount).doubleValue
        return isNegative ? -value : value
    }
}
