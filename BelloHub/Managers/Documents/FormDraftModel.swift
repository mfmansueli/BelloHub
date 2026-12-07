//
//  FormDraftModel.swift
//  BelloHub
//

import Foundation

/// Apple Intelligence on the iPhone for what the deterministic import could not decide (D189; form import fidelity,
/// C8): the parser reads the whole document, and the model is asked only about the flagged items, a few at a time so
/// each request fits its small context. It picks a verdict per item and never writes words, so it can only copy her
/// form (D9). Nothing leaves the iPhone. A test passes a fake; `-uiNoAI` forces the deterministic path.
@MainActor
protocol FormDraftModel {
    /// Whether the model can be used now, for a form written in `locale`'s language.
    func availability(for locale: Locale) -> FormDraftModelAvailability

    /// A verdict for each check it could decide. Throws when the model fails; the item then stays flagged.
    func decide(_ checks: [FormDraftCheck], locale: Locale) async throws -> [FormDraftVerdict]
}
