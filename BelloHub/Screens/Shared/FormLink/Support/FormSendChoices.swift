//
//  FormSendChoices.swift
//  BelloHub
//

import Foundation

/// The list of "Send form" and which one starts chosen (D132), with no IO.
enum FormSendChoices {
    /// The health form first (when she has one published), then her own forms in the library's order. A form with
    /// no questions cannot be sent and is left out.
    static func make(health: HealthFormTemplate?, forms: [CustomForm], access: FormsAccess) -> [FormSendChoice] {
        var choices: [FormSendChoice] = []
        if let health {
            choices.append(FormSendChoice(
                target: .health(version: health.version), title: nil, questionCount: health.questionKeys.count,
                needsPro: false
            ))
        }
        for form in forms where !form.questions.isEmpty {
            let target = FormLinkTarget.custom(formID: form.formID, version: form.version)
            choices.append(FormSendChoice(
                target: target, title: form.title, questionCount: form.questions.count,
                needsPro: FormLinkRules.needsPro(target, access: access)
            ))
        }
        return choices
    }

    /// The form she just made ("Create new form" comes back with it chosen), else the one she had chosen, else her
    /// first own form she can send, else the first one (the prototype opens on her own form with Pro, on the health
    /// form without).
    static func preselected(in choices: [FormSendChoice], preferredID: String?) -> FormSendChoice? {
        if let preferredID, let preferred = choices.first(where: { $0.id == preferredID }) { return preferred }
        return choices.first { $0.title != nil && !$0.needsPro } ?? choices.first
    }
}
