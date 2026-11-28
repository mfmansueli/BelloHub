//
//  TreatmentOptionEditing.swift
//  BelloHub
//

import Foundation

/// What a visit-form list needs for Edit and Delete of her own options (owner, 2026-11-28): the field, who keeps each
/// option it can show (`TreatmentFlowViewModel.optionOwners(for:)`) and the form that follows every change. The review
/// cards edit one proposed answer and pass none, so their lists offer neither.
@MainActor
struct TreatmentOptionEditing {
    let form: TreatmentFlowViewModel
    let field: TreatmentFormField
    /// By `OptionNameRules.key`.
    let owners: [String: TreatmentOptionOwner]

    init(form: TreatmentFlowViewModel, field: TreatmentFormField) {
        self.form = form
        self.field = field
        owners = form.optionOwners(for: field)
    }

    /// The row `name` as a target for Edit or Delete; nil for an option that is not hers to change.
    func target(_ name: String) -> TreatmentOptionTarget? {
        owners[OptionNameRules.key(name)].map { TreatmentOptionTarget(name: name, owner: $0) }
    }

    /// Whether the list needs her product list's model (some row is one of her products), and so on.
    var hasProducts: Bool { owners.values.contains { if case .product = $0 { true } else { false } } }
    var hasSavedWords: Bool { owners.values.contains { if case .saved = $0 { true } else { false } } }
    var hasTemplateOptions: Bool {
        owners.values.contains { owner in
            switch owner {
            case .answer, .choice: true
            case .product, .saved: false
            }
        }
    }
}
