//
//  FormSendChoices.swift
//  BelloHub
//

import Foundation

/// The list of "Send form" and which one starts chosen (D132), with no IO.
enum FormSendChoices {
    /// The form she just made first, then the health form (when she has one published), then her own forms in the
    /// library's order. A form with no questions cannot be sent and an archived one is not offered.
    static func make(
        health: HealthFormTemplate?, forms: [CustomForm], access: FormsAccess, newFormID: UUID? = nil
    ) -> [FormSendChoice] {
        var choices: [FormSendChoice] = []
        if let health {
            choices.append(FormSendChoice(
                target: .health(version: health.version), title: nil, questionCount: health.allQuestionKeys.count,
                needsPro: false
            ))
        }
        for form in forms where !form.questions.isEmpty && !form.isArchived {
            let target = FormLinkTarget(form)
            choices.append(FormSendChoice(
                target: target, title: form.title, questionCount: form.questions.count,
                needsPro: FormLinkRules.needsPro(target, access: access), isNew: form.formID == newFormID
            ))
        }
        return choices.filter(\.isNew) + choices.filter { !$0.isNew }
    }

    /// The form she just made ("Create new form" comes back with it chosen) or the one she had chosen: nil when it is
    /// not offered, never another in its place. With none asked for, her first own form she can send, else the first
    /// one (the prototype opens on her own form with Pro, on the health form without).
    static func preselected(in choices: [FormSendChoice], preferredID: String?) -> FormSendChoice? {
        if let preferredID { return choices.first { $0.id == preferredID } }
        return choices.first { $0.title != nil && !$0.needsPro } ?? choices.first
    }
}
