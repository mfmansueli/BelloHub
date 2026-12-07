//
//  FormImportCorpusAITests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The corpus through the Apple Intelligence path (form import fidelity, C8): the same documents, the parser, then the
/// on-device model on what the parser flagged. Runs only where the model is available (a real iPhone with Apple
/// Intelligence on: `scripts/test.sh device "<iPhone>" BelloHubTests/FormImportCorpusAITests`); elsewhere it is
/// skipped. Each fixture's scores are logged as one "AI-CORPUS |" table row, since a device cannot write into the repo.
@MainActor
@Suite(
    "Form import corpus, Apple Intelligence", .serialized,
    .enabled("Apple Intelligence is available") {
        await MainActor.run {
            AppleIntelligenceFormDraftModel().availability(for: Locale(identifier: "en_US")).usesModel
        }
    }
)
struct FormImportCorpusAITests {
    private static func locale(of fixture: String) -> Locale {
        let name = (fixture as NSString).deletingPathExtension
        if name.hasSuffix("-en") { return Locale(identifier: "en_US") }
        if name.hasSuffix("-es") { return Locale(identifier: "es_ES") }
        if name.hasSuffix("-it") { return Locale(identifier: "it_IT") }
        if name == "arabic" { return Locale(identifier: "ar") }
        return Locale(identifier: "pt_BR")
    }

    @Test("Every fixture keeps every question with the model deciding the flagged items, and is scored")
    func everyFixtureIsScored() async throws {
        let model = AppleIntelligenceFormDraftModel()
        for fixture in FormImportCorpusTests.fixtures {
            let parsed = try await FormImportCorpusTests.run(fixture, writes: false)
            let read = try await FormImportCorpusTests.read(fixture)
            let started = Date()
            let builder = FormImportBuilder(model: model)
            let (draft, method) = await builder.draft(from: read, locale: Self.locale(of: fixture))
            let seconds = Date().timeIntervalSince(started)
            let actual = FormImportGolden(file: fixture, source: read.layout.source, draft: draft)
            let score = FormImportCorpusScore(
                fixture: fixture, golden: parsed.golden, actual: actual, draft: draft, progressIsWhole: true
            )
            let cells = FormImportCorpusScore.criteria.map { criterion in
                (score.scores[criterion] ?? nil).map { String(format: "%.2f", $0) } ?? "–"
            }
            let asked = FormImportChunks.checks(in: parsed.draft).count
            print("AI-CORPUS | \(fixture) | \(method) | asked \(asked), left \(score.reviews) | "
                + "\(score.questions.expected)/\(score.questions.found) | " + cells.joined(separator: " | ")
                + String(format: " | %.2f | %.1f s |", score.total, seconds))
            #expect(score.questions.found >= score.questions.expected, "\(fixture) dropped questions")
        }
    }
}
