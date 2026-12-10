//
//  FormTextReaderTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The reader on files named as the owner's forms were (2026-12-09): an accent written the macOS way (a combining
/// accent) and a space before ".pdf".
@MainActor
@Suite("FormTextReader")
struct FormTextReaderTests {
    private final class BundleToken {}

    @Test("A PDF named with a decomposed accent and a space before .pdf is read, its name kept")
    func readsAnAccentedName() async throws {
        let name = "04_Microagulhamento_Convencional formula\u{301}rio .pdf"
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent(name)
        try FileManager.default.copyItem(at: fixture(), to: url)

        let text = try await FormTextReader().read(.file(url))

        #expect(text.pageCount > 0)
        #expect(text.lines.contains { $0.contains { $0.isLetter } })
        #expect(text.fileName == name)
    }

    @Test("A file iCloud lists but this iPhone does not have yet says so, not a bare could-not-open")
    func notOnThisIPhoneSaysSo() async {
        let error = CoordinatedFileError.notOnThisIPhone as NSError
        let files = CoordinatedFileReader(coordinator: FakeFileCoordinator(outcome: .fails(error)))
        let reader = FormTextReader(files: files)
        await #expect(throws: FormTextReadError.notOnThisIPhone) {
            try await reader.read(.file(URL(fileURLWithPath: "/tmp/form.pdf")))
        }
    }

    // MARK: - Helpers

    /// A real form with a text layer, from the import's corpus.
    private func fixture() throws -> URL {
        try #require(Bundle(for: BundleToken.self).url(forResource: "acne-fillable", withExtension: "pdf"))
    }
}
