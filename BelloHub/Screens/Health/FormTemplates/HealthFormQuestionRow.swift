//
//  HealthFormQuestionRow.swift
//  BelloHub
//

/// One row of the health form's list (D364): one of the app's questions, which she can switch off and move but not
/// reword, or one of hers, which she can also edit and delete.
enum HealthFormQuestionRow: Identifiable, Hashable {
    case app(HealthQuestion)
    case own(HealthOwnQuestion)

    var key: String {
        switch self {
        case .app(let question): question.key
        case .own(let question): question.key
        }
    }

    var id: String { key }

    /// The sentence the client reads.
    var prompt: String {
        switch self {
        case .app(let question): question.prompt
        case .own(let question): question.prompt
        }
    }
}
