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

    func read(_ source: FormImportSource) async throws(FormTextReadError) -> FormReadText {
        reads += 1
        return try result.get()
    }
}
