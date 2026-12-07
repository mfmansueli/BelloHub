//
//  FakeFormTextReader.swift
//  BelloHubTests
//

@testable import BelloHub
import UniformTypeIdentifiers

/// A reader that answers with fixed lines, or a failure, whatever the source.
@MainActor
final class FakeFormTextReader: FormTextReading {
    var result: Result<FormReadText, FormTextReadError>
    private(set) var reads = 0

    init(lines: [String], fileName: String? = "Form.pdf") {
        result = .success(FormReadText(lines: lines, pageCount: 1, fileName: fileName))
    }

    init(failing error: FormTextReadError) {
        result = .failure(error)
    }

    var allowedContentTypes: [UTType] { [.pdf] }

    /// Progress the fake reports before it answers, as a real reader would page by page.
    var steps: [FormImportProgress] = []

    func read(
        _ source: FormImportSource, progress: @escaping @MainActor @Sendable (FormImportProgress) -> Void
    ) async throws(FormTextReadError) -> FormReadText {
        reads += 1
        for step in steps { progress(step) }
        return try result.get()
    }
}
