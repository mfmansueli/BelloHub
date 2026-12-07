//
//  FormImportKind.swift
//  BelloHub
//

import Foundation

/// What her imported form is, chosen after it was read (plan section F2, canvas 12.1): her health form (free), a form
/// of her own questions (Pro), or a consent the client signs by link (section G, built by the consent package).
enum FormImportKind: String, CaseIterable, Identifiable, Sendable {
    case health
    case questions
    case consent

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .health: LocalizedStringResource("formImport.kind.health")
        case .questions: LocalizedStringResource("formImport.kind.questions")
        case .consent: LocalizedStringResource("formImport.kind.consent")
        }
    }

    /// A form of her questions and a consent by link are hers to make with Pro (D121); the health form is free.
    var needsPro: Bool { self != .health }

    var detail: LocalizedStringResource {
        switch self {
        case .health: LocalizedStringResource("formImport.kind.health.detail")
        case .questions: LocalizedStringResource("formImport.kind.questions.detail")
        case .consent: LocalizedStringResource("formImport.kind.consent.detail")
        }
    }
}
