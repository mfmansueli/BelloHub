//
//  ClientModeRules.swift
//  BelloHub
//

import Foundation

/// The rules of client mode (P4, D240), with no IO: when it locks for idleness, what still keeps "Sign" dimmed on a
/// consent, what stops "Continue" on a question (the page's rules, web/src/routes/form/customForm.ts), and which part a
/// question belongs to. Time is passed in, so every rule is tested with a fixed clock.
enum ClientModeRules {
    /// Two minutes without a touch lock client mode (F9h): the iPhone may have been left on a counter.
    static let idleLimit: TimeInterval = 120

    /// One part of a form: the questions under one heading (W2a's "Part 2 of 3 · heading").
    struct Part: Equatable, Sendable {
        let number: Int
        let total: Int
        /// The heading's words; nil for questions that come before the first heading.
        let heading: String?
    }

    // MARK: - Idle

    /// Whether client mode locks now: `limit` passed since the last touch. A clock set back never locks.
    static func isIdle(lastActivity: Date, now: Date, limit: TimeInterval = idleLimit) -> Bool {
        now.timeIntervalSince(lastActivity) >= limit
    }

    // MARK: - Consent

    /// What still keeps "Sign" dimmed, in the order the screen asks for it. Her image-use tick is never missing: the
    /// client may sign without it (D227).
    static func missing(_ state: ClientModeConsentState, consent: FormConsentText) -> [ClientModeMissing] {
        var missing: [ClientModeMissing] = []
        if !state.agrees { missing.append(.agreement) }
        if consent.asksInitials, let pages = consent.attachment?.pages.count,
           (0..<pages).contains(where: { state.initialled[$0] == nil }) {
            missing.append(.initials)
        }
        if trimmed(state.name).isEmpty { missing.append(.name) }
        if state.drawing == nil { missing.append(.signature) }
        if consent.asksSelfie, state.selfie == nil { missing.append(.selfie) }
        return missing
    }

    /// "Sign" lights up once nothing is missing.
    static func canSign(_ state: ClientModeConsentState, consent: FormConsentText) -> Bool {
        missing(state, consent: consent).isEmpty
    }

    /// After "Done" on the signature: straight to the front camera when the consent asks for a selfie she has not
    /// taken; otherwise back to the consent (W7-selfie, F9e-selfie).
    static func goesToSelfie(_ state: ClientModeConsentState, consent: FormConsentText) -> Bool {
        consent.asksSelfie && state.selfie == nil
    }

    // MARK: - Questions

    /// The questions shown one by one: every one but the section headings, which name the parts instead.
    static func steps(of page: PublicForm) -> [PublicForm.Question] {
        page.questions.filter { !$0.kind.isSection }
    }

    /// The part of a question, only when the form has more than one (a single part is never labelled).
    static func part(of questionID: UUID, in page: PublicForm) -> Part? {
        var parts: [(heading: String?, questions: [UUID])] = []
        for question in page.questions {
            if question.kind.isSection {
                parts.append((question.text, []))
            } else if parts.isEmpty {
                parts.append((nil, [question.id]))
            } else {
                parts[parts.count - 1].questions.append(question.id)
            }
        }
        let filled = parts.filter { !$0.questions.isEmpty }
        guard filled.count > 1, let index = filled.firstIndex(where: { $0.questions.contains(questionID) }) else {
            return nil
        }
        let heading = filled[index].heading.map(trimmed).flatMap { $0.isEmpty ? nil : $0 }
        return Part(number: index + 1, total: filled.count, heading: heading)
    }

    /// Why "Continue" stays: a required question with no answer, a number that is not one, a required photo or file
    /// request with nothing in it, a required signature without the name or the drawing. An optional one never stops.
    static func problem(
        of question: PublicForm.Question, in answers: ClientModeAnswers, locale: Locale
    ) -> ClientModeProblem? {
        switch question.kind {
        case .section:
            return nil
        case .photoRequest, .fileRequest:
            return question.isRequired && answers.itemCount(of: question) == 0 ? .required : nil
        case .signature:
            return question.isRequired && answers.value(of: question, locale: locale) == nil ? .signature : nil
        case .number:
            let typed = trimmed(answers.text(of: question))
            if !typed.isEmpty, answers.value(of: question, locale: locale) == nil { return .number }
            return question.isRequired && typed.isEmpty ? .required : nil
        case .text, .singleChoice, .multipleChoice, .yesNo:
            return question.isRequired && answers.value(of: question, locale: locale) == nil ? .required : nil
        }
    }

    // MARK: - Words

    /// The client's first name for the header and the end ("For Ana"); the whole name when it has no space.
    static func firstName(of name: String) -> String {
        let clean = trimmed(name)
        return clean.split(separator: " ").first.map(String.init) ?? clean
    }

    private static func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
