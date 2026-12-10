//
//  FormQuestionKind.swift
//  BelloHub
//

/// How a question of her own forms is answered. The raw value is stored in the vault and published to the client's
/// page, so **never rename one**. Only the choice kinds carry values per indicator (FormScoring); a text or number
/// answer is read by her, never counted.
enum FormQuestionKind: String, PersistedEnum, Identifiable {
    /// Free text: "Started a new product? Which one?"
    case text
    /// One choice among her answers.
    case singleChoice = "single"
    /// Several choices among her answers.
    case multipleChoice = "multiple"
    /// A number the client types (hours of sleep, glasses of water). Not counted: a typed number is not a value she
    /// gave an answer.
    case number
    /// Yes or no. Stored as the two fixed options `FormOption.yes` and `FormOption.no`, so each can carry values
    /// like any other answer; their words come from the app and the page, in the client's language.
    case yesNo
    /// Photos the client takes or picks on her phone (D188, C1): what to photograph, their purpose, how many and
    /// whether the page shows tips live in `CustomFormQuestion.photo`. Each photo travels in its own sealed envelope
    /// and lands in the visit with its purpose. Never counted.
    case photoRequest = "photo"
    /// Files the client sends (an exam, a report: a PDF or a photo, D188, C2); how many in `CustomFormQuestion.file`.
    /// Each file travels in its own sealed envelope and lands in Documents. Never counted.
    case fileRequest = "file"
    /// A heading of her document (form import fidelity, C1): its words are the question's text, its level is in
    /// `CustomFormQuestion.section`. Never answered, never required, never counted as a question.
    case section
    /// The client signs the words of the question, drawn on the page (form import fidelity, C5). The answer is a
    /// `FormSignatureAnswer` sealed inside the form's answer. Never counted.
    case signature

    static let fallback = FormQuestionKind.text

    var id: String { rawValue }

    /// The client picks among options: single, multiple or yes/no.
    var hasOptions: Bool {
        switch self {
        case .singleChoice, .multipleChoice, .yesNo: true
        case .text, .number, .photoRequest, .fileRequest, .section, .signature: false
        }
    }

    /// A heading, not something the client answers.
    var isSection: Bool { self == .section }

    /// Counted as a question of the form: everything but a section heading.
    var isQuestion: Bool { self != .section }

    /// The client answers with photos or files instead of words (`FormRequestRules`).
    var isRequest: Bool {
        self == .photoRequest || self == .fileRequest
    }

    /// She writes the options herself (yes/no has its two fixed ones).
    var hasOwnOptions: Bool {
        self == .singleChoice || self == .multipleChoice
    }

    /// An answer of this kind can add points to an indicator.
    var canScore: Bool { hasOptions }
}
