//
//  FormImportRoute.swift
//  BelloHub
//

/// The screens of the import after "Where from?", pushed in its own stack.
enum FormImportRoute: Hashable, Sendable {
    /// "What is it?"
    case kind
    /// Her questions, to check before saving a form.
    case questions
    /// The health form match (12.1), to check before saving.
    case health
}
