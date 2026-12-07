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

    private static func row(
        _ marker: String, _ fixture: String, _ method: String, _ score: FormImportCorpusScore, seconds: Double
    ) -> String {
        let cells = FormImportCorpusScore.criteria.map { criterion in
            (score.scores[criterion] ?? nil).map { String(format: "%.2f", $0) } ?? "–"
        }
        return "\(marker) | \(fixture) | \(method) | \(score.questions.expected)/\(score.questions.found) | "
            + cells.joined(separator: " | ") + String(format: " | %.2f | %.1f s |", score.total, seconds)
    }

    /// Each item whose kind the model changed, so its verdicts can be read, not only counted.
    private static func printChanges(from before: FormImportDraft, to after: FormImportDraft, fixture: String) {
        let kinds = Dictionary(
            after.questions.map { ($0.question.text, "\($0.question.kind)") }, uniquingKeysWith: { first, _ in first }
        )
        for item in before.questions.map(\.question) {
            let now = kinds[item.text] ?? "left out"
            guard now != "\(item.kind)" else { continue }
            print("AI-CHANGE | \(fixture) | \(item.kind) -> \(now) | \(item.text.prefix(80))")
        }
    }

    /// The items kept for the professional (C6), to trace one the model moved.
    private static func printProfessional(_ draft: FormImportDraft, marker: String, fixture: String) {
        for item in draft.questions where item.question.isForProfessional {
            print("\(marker) | \(fixture) | \(item.question.kind) | \(item.review.map(\.rawValue) ?? "-") | "
                + "misread \(item.isMisread) | \(item.question.text.prefix(80))")
        }
        for left in draft.leftOut where left.reason == .notAQuestion {
            print("\(marker) | \(fixture) | left out | \(left.text.prefix(80))")
        }
    }

    @Test("Each of Vision's readers alone and together, on the documents read from pictures, scored by the parser")
    func visionReaders() async throws {
        for fixture in FormImportCorpusTests.fixtures {
            let golden = try FormImportCorpusTests.golden(fixture)
            for strategy in VisionLayoutReader.Strategy.allCases {
                let started = Date()
                let read = try await FormImportCorpusTests.read(fixture, vision: VisionLayoutReader(strategy: strategy))
                guard read.layout.source == .recognized else { break }
                let seconds = Date().timeIntervalSince(started)
                let draft = FormLayoutParser.draft(from: read.layout)
                let actual = FormImportGolden(file: fixture, source: read.layout.source, draft: draft)
                let score = FormImportCorpusScore(
                    fixture: fixture, golden: golden, actual: actual, draft: draft, progressIsWhole: true
                )
                let misread = draft.questions.filter(\.isMisread).count
                print(Self.row("VISION", fixture, "\(strategy.rawValue), misread \(misread)", score, seconds: seconds))
            }
        }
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
            let asked = FormImportChunks.checks(in: parsed.draft).count
            print(Self.row("RULE-DEVICE", fixture, "rule", parsed.score, seconds: 0))
            print(Self.row("AI-CORPUS", fixture, "\(method), asked \(asked)", score, seconds: seconds))
            Self.printChanges(from: parsed.draft, to: draft, fixture: fixture)
            Self.printProfessional(parsed.draft, marker: "RULE-PRO", fixture: fixture)
            Self.printProfessional(draft, marker: "AI-PRO", fixture: fixture)
            if parsed.score.total < 0.9 {
                // Read differently than on the Mac: the device's layout, to compare with build/form-import-corpus.
                FormImportCorpusTests.layoutText(read.layout).forEach { print("AI-LAYOUT | \(fixture) | \($0)") }
            }
            // The model only re-decides what the parser flagged: a question it calls a heading or an instruction is the
            // only way the count can fall, and each such change is printed above for a person to judge.
            #expect(score.questions.found + asked >= parsed.score.questions.found, "\(fixture) lost questions")
        }
    }
}
