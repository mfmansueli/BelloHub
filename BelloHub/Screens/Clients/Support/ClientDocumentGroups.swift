//
//  ClientDocumentGroups.swift
//  BelloHub
//

import Foundation

/// Her documents in the order she needs them: what waits (for the client's answer, or a patch test she will read
/// later, D188 H2.6), what came and she has not looked at (answers, health forms, files the client sent, consents signed
/// by link, D231), and what is kept, each newest first. Every document is in exactly one group. Pure.
struct ClientDocumentGroups: Equatable, Sendable {
    let waiting: [ClientDocument]
    let toSee: [ClientDocument]
    let kept: [ClientDocument]

    var isEmpty: Bool { waiting.isEmpty && toSee.isEmpty && kept.isEmpty }

    init(
        links: [ClientFormLinkStatus], forms: [HealthForm], newFormIDs: Set<UUID>, answers: [ClientFormAnswerLine],
        papers: [ClientDocument], files: [ClientFile] = []
    ) {
        let newForms = forms.filter { newFormIDs.contains($0.id) }
        let keptForms = forms.filter { !newFormIDs.contains($0.id) }
        let waitingPapers = papers.filter(Self.waits)
        let newPapers = papers.filter(Self.isNew)
        waiting = Self.sorted(links.map(ClientDocument.link) + waitingPapers)
        toSee = Self.sorted(newForms.map(ClientDocument.healthForm)
            + answers.filter { !$0.isReviewed }.map(ClientDocument.answer)
            + files.filter(\.isNew).map(ClientDocument.file) + newPapers)
        kept = Self.sorted(keptForms.map(ClientDocument.healthForm)
            + answers.filter(\.isReviewed).map(ClientDocument.answer)
            + papers.filter { !Self.waits($0) && !Self.isNew($0) }
            + files.filter { !$0.isNew }.map(ClientDocument.file))
    }

    /// A patch test saved with "See later" waits with the links.
    private static func waits(_ document: ClientDocument) -> Bool {
        if case .patchTest(let test) = document { test.isWaiting } else { false }
    }

    /// A consent signed by link she has not opened yet (`ConsentReviewRules`).
    private static func isNew(_ document: ClientDocument) -> Bool {
        if case .consent(let consent) = document { ConsentReviewRules.needsReview(consent) } else { false }
    }

    private static func sorted(_ documents: [ClientDocument]) -> [ClientDocument] {
        documents.sorted { ($0.date ?? .distantPast, $1.id) > ($1.date ?? .distantPast, $0.id) }
    }
}
