//
//  ClientDocumentKind.swift
//  BelloHub
//

import Foundation

/// What a document of the record is, for its icon and the Kept filter (D188 H2, H3): health forms (answered or on
/// paper), her forms, consents (paper and link), files and patch tests. Every icon is in the Forms color (D158).
enum ClientDocumentKind: String, CaseIterable, Identifiable, Sendable {
    case healthForm
    case form
    case consent
    case file
    case patchTest

    var id: String { rawValue }

    var icon: Icon {
        switch self {
        case .healthForm: .clipboard
        case .form: .document
        case .consent: .signature
        case .file: .paperclip
        case .patchTest: .drop
        }
    }

    /// The filter's words, plural: "Health forms", "Patch tests".
    var filterTitle: LocalizedStringResource {
        switch self {
        case .healthForm: "clientRecord.documents.filter.healthForms"
        case .form: "clientRecord.documents.filter.forms"
        case .consent: "clientRecord.documents.filter.consents"
        case .file: "clientRecord.documents.filter.files"
        case .patchTest: "clientRecord.documents.filter.patchTests"
        }
    }
}
