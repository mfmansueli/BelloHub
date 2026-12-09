//
//  ConsentAttachProblem.swift
//  BelloHub
//

import Foundation

/// Why a document she chose did not become her consent (D227), said under the document row.
enum ConsentAttachProblem: Equatable, Sendable {
    case unreadable
    case tooLarge
    case tooManyPages

    /// From the reader's or the renderer's error; anything else could not be read.
    init(_ error: any Error) {
        switch error {
        case ConsentDocumentError.tooLarge: self = .tooLarge
        case ConsentRenderError.tooManyPages: self = .tooManyPages
        default: self = .unreadable
        }
    }

    var message: LocalizedStringResource {
        switch self {
        case .unreadable: "consentEditor.document.error.unreadable"
        case .tooLarge: "consentEditor.document.error.tooLarge"
        case .tooManyPages: "consentEditor.document.error.tooManyPages"
        }
    }
}
