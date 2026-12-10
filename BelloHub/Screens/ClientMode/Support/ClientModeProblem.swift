//
//  ClientModeProblem.swift
//  BelloHub
//

import Foundation

/// Why "Continue" does not move on from a question in client mode: the same reasons as the client's page
/// (web/src/routes/form/customForm.ts), so a form asks the same in person and by link.
enum ClientModeProblem: Equatable, Sendable {
    /// A required question, photo or file request left empty.
    case required
    /// The words typed are not a number.
    case number
    /// A required signature without the name or the drawing.
    case signature
}
