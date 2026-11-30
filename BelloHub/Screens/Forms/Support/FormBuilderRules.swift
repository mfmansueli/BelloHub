//
//  FormBuilderRules.swift
//  BelloHub
//

import Foundation

/// The builder's small rules with no IO: whether the draft differs from what is stored (Cancel asks first only
/// then), and the toast a save shows.
enum FormBuilderRules {
    /// Whether the draft, as it would be saved, differs from the stored form in its words or its content.
    static func differs(_ draft: CustomForm, from base: CustomForm) -> Bool {
        let lhs = CustomFormRules.cleaned(draft)
        let rhs = CustomFormRules.cleaned(base)
        return lhs.title != rhs.title || lhs.details != rhs.details || lhs.content != rhs.content
    }

    /// "Form created", "Saved", or "Saved as version 2. Earlier answers stay as they are."
    static func savedMessage(_ outcome: FormsService.SaveOutcome) -> String {
        switch outcome {
        case .created:
            return String(interface: LocalizedStringResource("formBuilder.saved.created"))
        case .updated, .unchanged:
            return String(interface: LocalizedStringResource("formBuilder.saved"))
        case .newVersion(let form):
            let version = form.version
            return String(interface: LocalizedStringResource(
                "formBuilder.saved.version",
                defaultValue: "Saved as version \(version). Earlier answers stay as they are."
            ))
        }
    }
}
