//
//  FormDraftVerdict.swift
//  BelloHub
//

/// The model's answer for one `FormDraftCheck`.
struct FormDraftVerdict: Hashable, Sendable {
    enum Choice: String, Hashable, Sendable, CaseIterable {
        case one
        case several
        case question
        case heading
        case instruction
    }

    let index: Int
    let choice: Choice
}
