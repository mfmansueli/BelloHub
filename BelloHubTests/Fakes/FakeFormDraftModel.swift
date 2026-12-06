//
//  FakeFormDraftModel.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// An Apple Intelligence that answers what the test says: any availability, fixed questions, or a failure. Records
/// whether it was asked, so a test sees that an unavailable model is never called.
@MainActor
final class FakeFormDraftModel: FormDraftModel {
    var state: FormDraftModelAvailability
    var answer: [CustomFormQuestion]
    var fails = false
    private(set) var calls = 0

    init(_ state: FormDraftModelAvailability = .available, answer: [CustomFormQuestion] = []) {
        self.state = state
        self.answer = answer
    }

    func availability(for locale: Locale) -> FormDraftModelAvailability { state }

    func questions(from lines: [String], locale: Locale) async throws -> [CustomFormQuestion] {
        calls += 1
        if fails { throw CancellationError() }
        return answer
    }
}
