//
//  ClientDocumentGroups.swift
//  BelloHub
//

import Foundation

/// Her documents in the order she needs them: what waits for the client's answer, what came and she has not looked at,
/// and what is kept, each newest first. Every document is in exactly one group. Pure.
struct ClientDocumentGroups: Equatable, Sendable {
    let waiting: [ClientDocument]
    let toSee: [ClientDocument]
    let kept: [ClientDocument]

    var isEmpty: Bool { waiting.isEmpty && toSee.isEmpty && kept.isEmpty }

    init(
        links: [ClientFormLinkStatus], forms: [HealthForm], newFormIDs: Set<UUID>, answers: [ClientFormAnswerLine],
        papers: [ClientDocument]
    ) {
        let newForms = forms.filter { newFormIDs.contains($0.id) }
        let keptForms = forms.filter { !newFormIDs.contains($0.id) }
        waiting = Self.sorted(links.map(ClientDocument.link))
        toSee = Self.sorted(newForms.map(ClientDocument.healthForm)
            + answers.filter { !$0.isReviewed }.map(ClientDocument.answer))
        kept = Self.sorted(keptForms.map(ClientDocument.healthForm)
            + answers.filter(\.isReviewed).map(ClientDocument.answer) + papers)
    }

    private static func sorted(_ documents: [ClientDocument]) -> [ClientDocument] {
        documents.sorted { ($0.date ?? .distantPast, $1.id) > ($1.date ?? .distantPast, $0.id) }
    }
}
