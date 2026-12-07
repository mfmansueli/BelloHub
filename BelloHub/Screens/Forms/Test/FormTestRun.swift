//
//  FormTestRun.swift
//  BelloHub
//

import Foundation

/// A try at answering one of her forms as the client would: the same introduction, questions and check of the answers
/// as the page (web/src/routes/form/customForm.ts), the same limits and rules that stop "Continue", and the answers are
/// read and scored with the code that reads the real ones. After the result she can go back and change any answer.
/// Only in memory: it is never a response, a count, a write or a request.
struct FormTestRun: Equatable, Sendable {
    /// Why "Continue" does not move on, the same two as the page.
    enum Problem: Equatable, Sendable {
        case required
        case number
    }

    enum Step: Equatable, Sendable {
        /// The title and the introduction.
        case intro
        case question(Int)
        /// "Check your answers".
        case review
        /// What only she sees.
        case result
    }

    let form: CustomForm
    let page: PublicForm
    private(set) var step = Step.intro
    /// Set when she tried to go on; answering clears it.
    private(set) var problem: Problem?
    private(set) var texts: [UUID: String] = [:]
    private(set) var choices: [UUID: [UUID]] = [:]
    /// She came from the check to change one answer: "Continue" and "Back" take her there again.
    private var isReturning = false

    init(form: CustomForm) {
        self.form = form
        page = PublicForm(form)
    }

    var index: Int {
        if case .question(let index) = step { index } else { 0 }
    }

    var question: PublicForm.Question? {
        guard case .question(let index) = step, page.questions.indices.contains(index) else { return nil }
        return page.questions[index]
    }

    var isFirst: Bool { step == .intro }
    var hasEnded: Bool { step == .result }

    func text(of question: PublicForm.Question) -> String { texts[question.id] ?? "" }

    func isPicked(_ optionID: UUID, in question: PublicForm.Question) -> Bool {
        choices[question.id]?.contains(optionID) ?? false
    }

    // MARK: - Answering

    mutating func write(_ text: String, for question: PublicForm.Question) {
        let limit = question.kind == .number ? FormPageRules.numberLimit : FormPageRules.textLimit(page)
        texts[question.id] = FormPageRules.limited(text, to: limit)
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

    /// The next step; stays and says why when the answer is missing.
    mutating func goOn(locale: Locale) {
        switch step {
        case .intro:
            step = page.questions.isEmpty ? .review : .question(0)
        case .question(let index):
            problem = question.flatMap { problem(of: $0, locale: locale) }
            guard problem == nil else { return }
            let isLast = index + 1 >= page.questions.count
            step = isReturning || isLast ? .review : .question(index + 1)
            if step == .review { isReturning = false }
        case .review:
            // The page also takes her to the first answer that stops the send.
            guard let index = page.questions.firstIndex(where: { problem(of: $0, locale: locale) != nil }) else {
                step = .result
                return
            }
            change(index)
            problem = problem(of: page.questions[index], locale: locale)
        case .result:
            break
        }
    }

    mutating func goBack() {
        problem = nil
        switch step {
        case .intro: break
        case .question(let index):
            if isReturning {
                isReturning = false
                step = .review
            } else {
                step = index > 0 ? .question(index - 1) : .intro
            }
        case .review: step = page.questions.isEmpty ? .intro : .question(page.questions.count - 1)
        case .result: step = .review
        }
    }

    /// "Change" beside an answer on the check.
    mutating func change(_ index: Int) {
        guard page.questions.indices.contains(index) else { return }
        isReturning = true
        step = .question(index)
    }

    mutating func restart() {
        self = FormTestRun(form: form)
    }

    /// The sample answers go when the app locks; the lock covers the test and keeps it open under it.
    mutating func lockChanged(isLocked: Bool) {
        if isLocked { restart() }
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
        // Photos and files are never sent from a test (D188, E): nothing to block on.
        if question.kind.isRequest { return nil }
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
            return FormNumberReader.read(trimmed(question), locale: locale).map { .number($0) }
        case .singleChoice, .multipleChoice, .yesNo:
            let picked = choices[question.id] ?? []
            let known = question.options.map(\.id).filter(picked.contains)
            return known.isEmpty ? nil : .choices(known)
        case .photoRequest, .fileRequest, .section, .signature:
            return nil
        }
    }
}
