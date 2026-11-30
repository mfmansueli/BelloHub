//
//  RecordTemplateTab.swift
//  BelloHub
//

import Foundation

/// The two halves of "Ficha e atendimento" (D130): what she keeps about the person, and what each visit asks.
enum RecordTemplateTab: String, CaseIterable, Identifiable, Sendable {
    case client
    case visit

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .client: "recordTemplate.tab.client"
        case .visit: "recordTemplate.tab.visit"
        }
    }

    var place: RecordFieldPlace {
        switch self {
        case .client: .client
        case .visit: .visit
        }
    }
}
