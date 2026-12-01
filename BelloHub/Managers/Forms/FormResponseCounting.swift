//
//  FormResponseCounting.swift
//  BelloHub
//

import Foundation

/// How many answers each of her forms has received, for the library's rows. FORMS-B stores the answers and makes its
/// repository conform; until then `FormsService` shows none (docs/plans/forms-contract.md section 3).
protocol FormResponseCounting: Sendable {
    /// Answers received per `formID`, every version together. A form with none may be missing.
    func responseCounts() async throws -> [UUID: Int]
}
