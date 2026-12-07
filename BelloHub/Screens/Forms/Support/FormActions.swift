//
//  FormActions.swift
//  BelloHub
//

/// What she can do with one of her saved forms, the same from its page and from holding it in the list.
struct FormActions {
    /// Nil for a consent: it has no questions to try (D188 G).
    let test: (() -> Void)?
    let edit: () -> Void
    let duplicate: () -> Void
    let archive: () -> Void
    /// Nil unless the form was never sent.
    let delete: (() -> Void)?
}
