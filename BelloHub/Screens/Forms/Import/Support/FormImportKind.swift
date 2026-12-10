//
//  FormImportKind.swift
//  BelloHub
//

import Foundation

/// What her imported paper is (plan section F2; forms plan F3c-tipo, D225): her health form (free), a form of her own
/// questions (Pro), or a consent the client signs by link (Pro, its own editor, F5c). The review's Tipo picker starts
/// on what the rules suggest (`FormImportKindRules`).
enum FormImportKind: String, CaseIterable, Identifiable, Sendable {
    case health
    case questions
    case consent

    var id: String { rawValue }

    /// "Form", "Health form", "Consent".
    var title: LocalizedStringResource {
        switch self {
        case .health: LocalizedStringResource("formImport.kind.health")
        case .questions: LocalizedStringResource("formImport.kind.form")
        case .consent: LocalizedStringResource("formImport.kind.consent")
        }
    }

    /// A form of her questions and a consent by link are hers to make with Pro (D121); the health form is free.
    var needsPro: Bool { self != .health }
}
