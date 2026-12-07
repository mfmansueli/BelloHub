//
//  FormImportBuilder.swift
//  BelloHub
//

import Foundation

/// Turns what was read into the draft she reviews (D189; form import fidelity, C8): the deterministic parser reads the
/// whole document on every iPhone; when Apple Intelligence is available for the form's language, it is asked only
/// about what the parser flagged, a chunk at a time (`FormImportChunks`), and says how far it is (C10). A failed or
/// stopped chunk leaves its items flagged for her. Not a View or a ViewModel, so every branch is tested with a fake.
@MainActor
struct FormImportBuilder {
    /// How the draft was built, for the review's line.
    enum Method: Equatable, Sendable {
        case intelligence
        case rule
    }

    let model: any FormDraftModel

    func draft(
        from read: FormReadText, locale: Locale,
        progress: @MainActor (FormImportProgress) -> Void = { _ in }
    ) async -> (FormImportDraft, Method) {
        progress(FormImportProgress(stage: .building, done: 0, total: 1))
        let parsed = FormLayoutParser.draft(from: read.layout)
        progress(FormImportProgress(stage: .building, done: 1, total: 1))
        let checks = FormImportChunks.checks(in: parsed)
        guard !checks.isEmpty, model.availability(for: locale).usesModel else { return (parsed, .rule) }
        let chunks = FormImportChunks.chunks(checks)
        var verdicts: [FormDraftVerdict] = []
        for (index, chunk) in chunks.enumerated() {
            if Task.isCancelled { break }
            progress(FormImportProgress(stage: .resolving, done: index, total: chunks.count))
            if let decided = try? await model.decide(chunk, locale: locale) { verdicts += decided }
        }
        progress(FormImportProgress(stage: .resolving, done: chunks.count, total: chunks.count))
        guard !verdicts.isEmpty else { return (parsed, .rule) }
        return (FormImportChunks.merged(verdicts, into: parsed, asked: checks), .intelligence)
    }
}
