//
//  FakeFormDraftModel.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// An Apple Intelligence that answers what the test says: any availability, a fixed verdict, or a failure. Records
/// every chunk it was given, so a test sees the chunks' sizes and that an unavailable model is never called.
@MainActor
final class FakeFormDraftModel: FormDraftModel {
    var state: FormDraftModelAvailability
    /// The verdict for each check; nil leaves it undecided.
    var verdict: (FormDraftCheck) -> FormDraftVerdict.Choice?
    var fails = false
    private(set) var chunks: [[FormDraftCheck]] = []

    var calls: Int { chunks.count }

    init(_ state: FormDraftModelAvailability = .available,
         verdict: @escaping (FormDraftCheck) -> FormDraftVerdict.Choice? = { _ in nil }) {
        self.state = state
        self.verdict = verdict
    }

    func availability(for locale: Locale) -> FormDraftModelAvailability { state }

    func decide(_ checks: [FormDraftCheck], locale: Locale) async throws -> [FormDraftVerdict] {
        chunks.append(checks)
        if fails { throw CancellationError() }
        return checks.compactMap { check in verdict(check).map { FormDraftVerdict(index: check.index, choice: $0) } }
    }
}
