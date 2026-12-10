//
//  ConsentContentMode.swift
//  BelloHub
//

import Foundation

/// How her consent gives the client what to read (D227, canvas F5a, F5b): her words in the box, or her own document
/// shown as it is, page by page.
enum ConsentContentMode: String, CaseIterable, Identifiable, Sendable {
    case text
    case document

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .text: "consentEditor.mode.text"
        case .document: "consentEditor.mode.document"
        }
    }
}
