//
//  FormImportCorpusTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Foundation
import Testing

/// The import's corpus (form import fidelity, docs/plans/form-import-fidelity-2026-12.md): fifteen synthetic
/// documents of the kinds real forms come in (fillable, flat, scanned, photographed, Word, two columns, tables, grids,
/// scales, a drawing, a consent, an office block, a question across pages, five languages, a messy one), each read by
/// the real reader and parsed with no model, then scored against its hand-written golden. The acne form's golden must
/// match exactly; every score is written to docs/agent-notes/form-import-fidelity-2026-12.md.
@MainActor
@Suite("Form import corpus", .serialized)
struct FormImportCorpusTests {
    private final class BundleToken {}

    static let fixtures = [
        "acne-fillable.pdf", "acne-scanned.pdf", "intake-flat-en.pdf", "scan-es.jpg", "word-it.docx",
        "two-columns-en.pdf", "yesno-table-pt.pdf", "grid-es.pdf", "scales-pt.pdf", "diagram-en.pdf",
        "consent-signature.pdf", "office-use-en.pdf", "continued-en.pdf", "arabic.pdf", "messy-pt.pdf"
    ]

    @Test("The acne form's fillable PDF gives its golden exactly")
    func acneMatchesItsGolden() async throws {
        let result = try await Self.run("acne-fillable.pdf")
        for (index, pair) in zip(result.golden.items, result.actual.items).enumerated() where pair.0 != pair.1 {
            Issue.record("item \(index + 1): expected \(pair.0), got \(pair.1)")
        }
        #expect(result.actual.items.count == result.golden.items.count)
        #expect(result.actual.title == result.golden.title)
        #expect(result.draft.documentQuestions.filter { !$0.question.isForProfessional }.count == 114)
    }

    @Test("Every fixture keeps every question and is scored")
    func everyFixtureIsScored() async throws {
        var scores: [FormImportCorpusScore] = []
        for fixture in Self.fixtures {
            let result = try await Self.run(fixture)
            scores.append(result.score)
            #expect(result.score.questions.found >= result.score.questions.expected, "\(fixture) dropped questions")
        }
        Self.writeReport(scores)
    }

    @Test("Plain lines (a typed form, a test's reader) go through the same parser")
    func plainLines() {
        let sets: [String: [String]] = [
            "lines-sample": ScriptedFormTextReader.sampleLines,
            "lines-health": ScriptedFormTextReader.healthLines,
            "lines-vm": [
                "ANAMNESIS FORM", "Name: ______", "Do you have any allergies? ( ) Yes ( ) No",
                "Do you use acids on your skin? ( ) Yes ( ) No", "Skin type: dry, oily, combination",
                "Signature: ______"
            ],
            "lines-builder": [
                "SKIN FORM", "Name: ________", "Do you use acids on your skin? ( ) Yes ( ) No",
                "Treatments: ( ) Peeling ( ) Laser ( ) Microneedling", "Products you use at home:"
            ],
            "lines-details": [
                "SKIN FORM",
                "Please answer every question as honestly as you can, so the session is planned around you.",
                "1. Do you have any allergies? ( ) Yes ( ) No"
            ]
        ]
        for (name, lines) in sets {
            let draft = FormLayoutParser.draft(from: FormLayout(lines: lines))
            Self.writeActual(FormImportGolden(file: name, source: .textPDF, draft: draft), name: name)
            let left = draft.leftOut.map { "\($0.reason): \($0.text)" }.joined(separator: "\n")
            try? left.write(to: Self.root.appendingPathComponent("build/form-import-corpus/\(name).left.txt"),
                            atomically: true, encoding: .utf8)
        }
    }

    // MARK: - Helpers

    struct Run {
        var golden: FormImportGolden
        var actual: FormImportGolden
        var draft: FormImportDraft
        var score: FormImportCorpusScore
    }

    /// The fixture read by the real reader, as the app reads it (or with one of Vision's readers alone).
    static func read(
        _ fixture: String, vision: VisionLayoutReader = VisionLayoutReader()
    ) async throws -> FormReadText {
        let name = (fixture as NSString).deletingPathExtension
        let bundle = Bundle(for: BundleToken.self)
        let url = try #require(bundle.url(forResource: name, withExtension: (fixture as NSString).pathExtension))
        return try await FormTextReader(vision: vision).read(.file(url))
    }

    /// The fixture's hand-written golden.
    static func golden(_ fixture: String) throws -> FormImportGolden {
        let name = (fixture as NSString).deletingPathExtension
        let url = try #require(Bundle(for: BundleToken.self).url(forResource: name + ".golden", withExtension: "json"))
        return try JSONDecoder().decode(FormImportGolden.self, from: Data(contentsOf: url))
    }

    static func run(_ fixture: String, writes: Bool = true) async throws -> Run {
        let name = (fixture as NSString).deletingPathExtension
        let bundle = Bundle(for: BundleToken.self)
        let url = try #require(bundle.url(forResource: name, withExtension: (fixture as NSString).pathExtension))
        let goldenURL = try #require(bundle.url(forResource: name + ".golden", withExtension: "json"))
        let golden = try JSONDecoder().decode(FormImportGolden.self, from: Data(contentsOf: goldenURL))
        var steps: [FormImportProgress] = []
        let read = try await FormTextReader().read(.file(url)) { steps.append($0) }
        let draft = FormLayoutParser.draft(from: read.layout)
        let actual = FormImportGolden(file: fixture, source: read.layout.source, draft: draft)
        let whole = steps.last.map { $0.done == $0.total } == true
            && zip(steps, steps.dropFirst()).allSatisfy { $0.fraction <= $1.fraction || $0.stage != $1.stage }
        let score = FormImportCorpusScore(
            fixture: fixture, golden: golden, actual: actual, draft: draft, progressIsWhole: whole
        )
        if writes {
            writeActual(actual, name: name)
            writeLayout(read.layout, name: name)
        }
        return Run(golden: golden, actual: actual, draft: draft, score: score)
    }

    private static var root: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent()
    }

    /// What the parser gave, next to the build, to compare with the golden by eye.
    private static func writeActual(_ actual: FormImportGolden, name: String) {
        let folder = root.appendingPathComponent("build/form-import-corpus")
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        try? encoder.encode(actual).write(to: folder.appendingPathComponent(name + ".json"))
    }

    /// The lines as read, with their runs, for finding why a rule missed.
    private static func writeLayout(_ layout: FormLayout, name: String) {
        let url = root.appendingPathComponent("build/form-import-corpus/\(name).layout.txt")
        try? layoutText(layout).joined(separator: "\n").write(to: url, atomically: true, encoding: .utf8)
    }

    /// The layout as lines a person can read: each line's place, size and runs, then the page's fields.
    static func layoutText(_ layout: FormLayout) -> [String] {
        var text: [String] = []
        for (index, page) in layout.pages.enumerated() {
            text.append("=== page \(index + 1)")
            for line in page.lines {
                let head = String(format: "y%.0f x%.0f s%.1f%@", line.frame.minY, line.frame.minX, line.fontSize,
                                  line.isBold ? " b" : "")
                text.append(head + " | " + line.runs.map(\.text).joined(separator: " ‖ "))
            }
            for widget in page.widgets {
                text.append(String(format: "  [%@ %@ y%.0f x%.0f h%.0f]", widget.kind.rawValue, widget.name,
                                   widget.frame.minY, widget.frame.minX, widget.frame.height))
            }
        }
        return text
    }

    private static func writeReport(_ scores: [FormImportCorpusScore]) {
        var lines = [
            "# Form import fidelity: scores of the deterministic path",
            "",
            "Written by `FormImportCorpusTests` (BelloHubTests) on each run; the Apple Intelligence path is",
            "scored on the device below the table. 1.00 is right; \"–\": the fixture has nothing to score.",
            "",
            "| Fixture | Questions (expected/found) | Review | "
                + FormImportCorpusScore.criteria.joined(separator: " | ") + " | Mean |",
            "|---|---|---|" + String(repeating: "---|", count: FormImportCorpusScore.criteria.count) + "---|"
        ]
        for score in scores {
            let cells = FormImportCorpusScore.criteria.map { criterion in
                (score.scores[criterion] ?? nil).map { String(format: "%.2f", $0) } ?? "–"
            }
            let counts = "\(score.questions.expected)/\(score.questions.found) | \(score.reviews)"
            lines.append("| \(score.fixture) | \(counts) | " + cells.joined(separator: " | ")
                + String(format: " | %.2f |", score.total))
        }
        let url = root.appendingPathComponent("build/form-import-corpus/scores.md")
        try? (lines.joined(separator: "\n") + "\n").write(to: url, atomically: true, encoding: .utf8)
    }
}
