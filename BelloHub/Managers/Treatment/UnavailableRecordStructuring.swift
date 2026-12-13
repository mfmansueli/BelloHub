//
//  UnavailableRecordStructuring.swift
//  BelloHub
//

import Foundation

/// The v1 default: no AI yet, so the flow goes to the manual form.
struct UnavailableRecordStructuring: RecordStructuring {
    struct NotAvailable: Error {}

    func isAvailable(for locale: Locale) async -> Bool { false }

    func structure(
        transcript: String, fields: [StructuringField], locale: Locale
    ) async throws -> StructuredRecordDraft {
        throw NotAvailable()
    }
}
