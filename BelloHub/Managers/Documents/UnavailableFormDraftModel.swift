//
//  UnavailableFormDraftModel.swift
//  BelloHub
//

import Foundation

/// A model that is never available: `-uiNoAI` in a UI test, and every UI test that does not ask for the scripted
/// one, so the rule path is what runs on a simulator.
struct UnavailableFormDraftModel: FormDraftModel {
    var reason = FormDraftModelAvailability.deviceNotEligible

    func availability(for locale: Locale) -> FormDraftModelAvailability { reason }

    func decide(_ checks: [FormDraftCheck], locale: Locale) async throws -> [FormDraftVerdict] {
        throw CancellationError()
    }
}
