//
//  KnowledgeSection+Title.swift
//  BelloHub
//

import SwiftUI

extension KnowledgeSection {
    /// The heading of the list, in the reader's language.
    var title: LocalizedStringKey {
        switch self {
        case .allergies: "clientKnowledge.section.allergies"
        case .sensitivities: "clientKnowledge.section.sensitivities"
        case .preferences: "clientKnowledge.section.preferences"
        case .recurringRequests: "clientKnowledge.section.recurringRequests"
        }
    }

    /// The same heading for the pushed list's bar (`ChoiceListView` takes a resource).
    var titleResource: LocalizedStringResource {
        switch self {
        case .allergies: "clientKnowledge.section.allergies"
        case .sensitivities: "clientKnowledge.section.sensitivities"
        case .preferences: "clientKnowledge.section.preferences"
        case .recurringRequests: "clientKnowledge.section.recurringRequests"
        }
    }
}
