//
//  FormBuilderRules.swift
//  BelloHub
//

import Foundation

/// The toast a save shows in the builder.
enum FormBuilderRules {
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
