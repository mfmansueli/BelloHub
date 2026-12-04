//
//  FormAnswerShows.swift
//  BelloHub
//

/// What the answer's Filter shows (D163, F1).
enum FormAnswerShows: String, CaseIterable, Identifiable {
    case all
    case changed

    var id: String { rawValue }
}
