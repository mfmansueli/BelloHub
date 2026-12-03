//
//  RecordTemplateTab.swift
//  BelloHub
//

import SwiftUI

/// The two halves of "Ficha e atendimento" (D130): what she keeps about the person, and what each visit asks.
enum RecordTemplateTab: String, CaseIterable, Identifiable, Sendable {
    case client
    case visit

    var id: String { rawValue }

    var title: LocalizedStringResource { place.title }

    /// The line under the tabs: when the open half is filled in and where it shows (boards 8B, 8C).
    var line: LocalizedStringKey {
        switch self {
        case .client: "recordField.tab.client.line"
        case .visit: "recordField.tab.visit.line"
        }
    }

    var place: RecordFieldPlace {
        switch self {
        case .client: .client
        case .visit: .visit
        }
    }
}
