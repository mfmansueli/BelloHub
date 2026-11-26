//
//  ExportFormLine.swift
//  BelloHub
//

import Foundation

/// One answer of a health form as the export prints it: the question in the export's language and what the client
/// answered (`HealthAnswerSummary`), worked out before the pure builder runs.
struct ExportFormLine: Equatable, Sendable {
    let question: String
    let answer: String
}
