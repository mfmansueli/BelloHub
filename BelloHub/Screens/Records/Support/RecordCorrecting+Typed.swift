//
//  RecordCorrecting+Typed.swift
//  BelloHub
//

import Foundation

extension RecordCorrecting {
    /// The box says something else than the field does now: picking another field would drop it.
    var hasTypedValue: Bool {
        guard let draft else { return false }
        return RecordEditRules.normalized(draft.newValue) != RecordEditRules.normalized(draftCurrentValue ?? "")
    }
}
