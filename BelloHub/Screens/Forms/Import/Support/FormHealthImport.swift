//
//  FormHealthImport.swift
//  BelloHub
//

/// Her paper health form read against the health form (canvas 12.1): the lines that match a question the health form
/// already has (they switch it on), the rest as her own new questions, and what was left out (name, date and
/// signature, which the app already asks for).
struct FormHealthImport: Hashable, Sendable {
    /// A line that matches a health form question.
    struct Match: Identifiable, Hashable, Sendable {
        let key: String
        let line: Int
        let source: String

        var id: String { key }
    }

    var matches: [Match]
    var own: [FormImportQuestion]
    var leftOut: [FormImportLeftOut]
}
