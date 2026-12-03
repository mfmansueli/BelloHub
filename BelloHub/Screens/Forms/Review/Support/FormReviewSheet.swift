//
//  FormReviewSheet.swift
//  BelloHub
//

/// What opens over an answer.
enum FormReviewSheet: String, Identifiable {
    /// Where the points come from.
    case points
    /// The answer next to the one before.
    case comparison
    /// Keeping an answer in the client's fields.
    case remember

    var id: String { rawValue }
}
