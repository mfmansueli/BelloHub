//
//  FormImportKitTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Foundation
import Testing

/// The owner's import test kit (BelloHubTests/Resources/FormImport/Kit: ten synthetic aesthetic forms, a photo of
/// three of them and a Word copy of one, and `kit-gabarito.json`), read by the real reader and converted by the rules,
/// with no model: reading and conversion are scored apart (`FormImportKitScore`) and written to
/// build/form-import-kit/scores.md. The Apple Intelligence run is `FormImportCorpusAITests.kit()` on the iPhone.
///
/// Case 09 (cards, PDF and photo) is the held-out sample: no rule was written or tuned while looking at it, so its
/// score says how the import does on a layout it has not seen.
@MainActor
@Suite("Form import test kit", .serialized)
struct FormImportKitTests {
    private final class BundleToken {}

    static let heldOut: Set<String> = ["09"]

    static var bundle: Bundle { Bundle(for: BundleToken.self) }

    struct Run {
        var score: FormImportKitScore
        var read: FormReadText
        var draft: FormImportDraft
    }

    /// One input read as the app reads it and converted by the rules alone.
    static func run(_ input: String, of kitCase: FormImportKitCase) async throws -> Run {
        let name = (input as NSString).deletingPathExtension
        let url = try #require(bundle.url(forResource: name, withExtension: (input as NSString).pathExtension))
        let read = try await FormTextReader().read(.file(url))
        let draft = FormLayoutParser.draft(from: read.layout)
        let score = FormImportKitScore(input: input, kitCase: kitCase, lines: read.lines, draft: draft)
        return Run(score: score, read: read, draft: draft)
    }

    @Test("Every input of the kit is read and converted, and scored apart")
    func everyInputIsScored() async throws {
        let cases = try FormImportKitCase.all(in: Self.bundle)
        #expect(cases.count == 10)
        var rows: [String] = []
        for kitCase in cases {
            for input in kitCase.inputs {
                let result = try await Self.run(input, of: kitCase)
                rows.append(Self.row(result.score, held: Self.heldOut.contains(kitCase.id), method: "rule"))
                Self.write(result, input: input)
                #expect(result.score.adminLeaks.isEmpty, "\(input): administrative lines became questions")
            }
        }
        Self.writeReport(rows)
    }

    // MARK: - Report

    static func row(_ score: FormImportKitScore, held: Bool, method: String) -> String {
        let reading = "\(score.readFound)/\(score.readTotal), order " + String(format: "%.2f", score.readOrder)
        let fields = "\(score.matched)/\(score.expected), +\(score.added.count), ?\(score.flagged.count)"
        return "| \(score.input)\(held ? " (held out)" : "") | \(method) | \(reading) | "
            + String(format: "%.2f", score.reading) + " | \(fields) | "
            + String(format: "%.2f", score.conversion) + " | \(score.notes) |"
    }

    static let header = [
        "| Input | Method | Read (words found, order) | Reading | Fields kept, +added, ?flagged | Conversion | Notes |",
        "|---|---|---|---|---|---|---|"
    ]

    private static var folder: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("build/form-import-kit")
    }

    private static func write(_ result: Run, input: String) {
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let name = input.replacingOccurrences(of: ".", with: "-")
        let actual = FormImportGolden(file: input, source: result.read.layout.source, draft: result.draft)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        try? encoder.encode(actual).write(to: folder.appendingPathComponent(name + ".json"))
        let layout = FormImportCorpusTests.layoutText(result.read.layout).joined(separator: "\n")
        try? layout.write(to: folder.appendingPathComponent(name + ".layout.txt"), atomically: true, encoding: .utf8)
        let ordered = FormLayoutOrder.elements(of: result.read.layout).elements.map { element in
            let place = "p\(element.page) y\(Int(element.frame.minY)) x\(Int(element.frame.minX)) | "
            return switch element.content {
            case .line(let line): place + line.runs.map(\.text).joined(separator: " ‖ ")
            case .field: place + "[field]"
            case .options: place + "[options]"
            }
        }
        try? ordered.joined(separator: "\n")
            .write(to: folder.appendingPathComponent(name + ".ordered.txt"), atomically: true, encoding: .utf8)
        let left = result.draft.leftOut.map { "\($0.reason): \($0.text)" }.joined(separator: "\n")
        try? left.write(to: folder.appendingPathComponent(name + ".left.txt"), atomically: true, encoding: .utf8)
    }

    private static func writeReport(_ rows: [String]) {
        let lines = ["# Import test kit: rules only (simulator)", ""] + header + rows
        try? (lines.joined(separator: "\n") + "\n")
            .write(to: folder.appendingPathComponent("scores.md"), atomically: true, encoding: .utf8)
    }
}
