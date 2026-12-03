//
//  CustomFormDraft.swift
//  BelloHub
//

import Foundation

/// What she is building and has not saved yet, one per form. Kept apart from her forms, so a draft is never listed as
/// one, sent or answered. It holds everything she wrote, the question or indicator left half-written included, so the
/// builder opens again where she stopped, after the app was closed or the iPhone restarted.
struct CustomFormDraft: Identifiable, Hashable, Codable, Sendable {
    /// A question open in its editor when she stopped. `number` is nil for a new one.
    struct OpenQuestion: Hashable, Codable, Sendable {
        var question: CustomFormQuestion
        var number: Int?
    }

    /// An indicator open in its editor when she stopped.
    struct OpenIndicator: Hashable, Codable, Sendable {
        var indicator: FormIndicator
        var isNew: Bool
    }

    var form: CustomForm
    /// The saved version she started from; nil for a form never saved.
    var baseVersion: Int?
    var openQuestion: OpenQuestion?
    var openIndicator: OpenIndicator?
    var updatedAt: Date

    var id: UUID { form.formID }
    var isNewForm: Bool { baseVersion == nil }

    /// The form with the question or the indicator she left half written in its place, so a copy of the draft holds
    /// everything she wrote.
    var formAsWritten: CustomForm {
        var written = form
        if let open = openQuestion?.question {
            if let index = written.questions.firstIndex(where: { $0.id == open.id }) {
                written.questions[index] = open
            } else {
                written.questions.append(open)
            }
        }
        if let open = openIndicator?.indicator {
            if let index = written.indicators.firstIndex(where: { $0.id == open.id }) {
                written.indicators[index] = open
            } else {
                written.indicators.append(open)
            }
        }
        return written
    }
}
