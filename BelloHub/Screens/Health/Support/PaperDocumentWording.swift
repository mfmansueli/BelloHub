//
//  PaperDocumentWording.swift
//  BelloHub
//

import Foundation

/// What the consent record and the client file sheets say when the document she chose cannot be kept. One owner for
/// both sheets; a file still in iCloud says what every importer says (`CoordinatedFileError.notice`).
enum PaperDocumentWording {
    static func error(_ error: any Error) -> LocalizedStringResource {
        if let reason = CoordinatedFileError(error) { return reason.notice }
        return switch error {
        case ConsentDocumentError.tooLarge: LocalizedStringResource("consent.document.tooLarge")
        default: LocalizedStringResource("consent.document.error")
        }
    }
}
