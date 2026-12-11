//
//  ClientDocumentGroups.swift
//  BelloHub
//

import Foundation

/// Her documents in two parts (A23a, CV-DO1, D304): what waits on the client (a link not answered yet, or a patch
/// test she will read later, D188 H2.6) and what is on file, each newest first. What came and she has not opened yet
/// (an answer, a health form, a file the client sent, a consent signed by link, D231) stays in its place in "On file",
/// marked with a dot (`isNew`), instead of a third group. Every document is in exactly one part. Pure.
struct ClientDocumentGroups: Equatable, Sendable {
    let waiting: [ClientDocument]
    let kept: [ClientDocument]
    /// The documents that came and she has not opened yet, by id: their rows carry the dot.
    let newIDs: Set<String>

    var isEmpty: Bool { waiting.isEmpty && kept.isEmpty }

    init(
        links: [ClientFormLinkStatus], forms: [HealthForm], newFormIDs: Set<UUID>, answers: [ClientFormAnswerLine],
        papers: [ClientDocument], files: [ClientFile] = []
    ) {
        let waitingPapers = papers.filter(Self.waits)
        waiting = Self.sorted(links.map(ClientDocument.link) + waitingPapers)
        let kept = Self.sorted(forms.map(ClientDocument.healthForm) + answers.map(ClientDocument.answer)
            + papers.filter { !Self.waits($0) } + files.map(ClientDocument.file))
        self.kept = kept
        newIDs = Set(kept.filter { Self.isNew($0, newFormIDs: newFormIDs) }.map(\.id))
    }

    func isNew(_ document: ClientDocument) -> Bool { newIDs.contains(document.id) }

    /// A patch test saved with "See later" waits with the links.
    private static func waits(_ document: ClientDocument) -> Bool {
        if case .patchTest(let test) = document { test.isWaiting } else { false }
    }

    /// Came and not opened: a health form not seen yet, an answer not reviewed, a file the client sent, a consent
    /// signed by link (`ConsentReviewRules`).
    private static func isNew(_ document: ClientDocument, newFormIDs: Set<UUID>) -> Bool {
        switch document {
        case .healthForm(let form): newFormIDs.contains(form.id)
        case .answer(let answer): !answer.isReviewed
        case .file(let file): file.isNew
        case .consent(let consent): ConsentReviewRules.needsReview(consent)
        case .link, .patchTest: false
        }
    }

    private static func sorted(_ documents: [ClientDocument]) -> [ClientDocument] {
        documents.sorted { ($0.date ?? .distantPast, $1.id) > ($1.date ?? .distantPast, $0.id) }
    }
}
