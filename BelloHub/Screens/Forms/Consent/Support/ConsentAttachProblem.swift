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
    /// The file is in iCloud and not on this iPhone yet: the same words as every importer (`CoordinatedFileError`).
    case fileInICloud(CoordinatedFileError)

    /// From the reader's or the renderer's error; anything else could not be read.
    init(_ error: any Error) {
        switch error {
        case ConsentDocumentError.tooLarge: self = .tooLarge
        case ConsentRenderError.tooManyPages: self = .tooManyPages
        default: self = CoordinatedFileError(error).map(Self.fileInICloud) ?? .unreadable
        }
    }

    var message: LocalizedStringResource {
        switch self {
        case .unreadable: "consentEditor.document.error.unreadable"
        case .tooLarge: "consentEditor.document.error.tooLarge"
        case .tooManyPages: "consentEditor.document.error.tooManyPages"
        case .fileInICloud(let reason): reason.notice
        }
    }
}
