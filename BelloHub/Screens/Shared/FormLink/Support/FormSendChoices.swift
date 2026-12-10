//
//  FormSendChoices.swift
//  BelloHub
//

import Foundation

/// The list of "Send form" and which one starts chosen (D132), with no IO.
enum FormSendChoices {
    /// The form she just made first, then the health form (when she has one published), then her own forms in the
    /// library's order. A form with no questions cannot be sent and an archived one is not offered.
    /// `lastSent` (`lastSent(_:)`) marks when each was last sent, for "Recently sent". "Ask for a signature" lists only
    /// her consents with words (D188 G), never the health form or a form of questions. `includesConsents` adds her
    /// consents after her forms (the record's Send of several, F8a, D250).
    static func make(
        health: HealthFormTemplate?, forms: [CustomForm], access: FormsAccess, newFormID: UUID? = nil,
        lastSent: [String: Date] = [:], purpose: FormSendPurpose = .forms, includesConsents: Bool = false
    ) -> [FormSendChoice] {
        if purpose == .signature {
            return order(consents(forms, access: access, newFormID: newFormID, lastSent: lastSent))
        }
        var choices: [FormSendChoice] = []
        if let health {
            let target = FormLinkTarget.health(version: health.version)
            choices.append(FormSendChoice(
                target: target, title: nil, questionCount: health.allQuestionKeys.count, needsPro: false,
                lastSentAt: lastSent[FormSendChoice.id(of: target)]
            ))
        }
        for form in forms where form.kind == .questions && !form.questions.isEmpty && !form.isArchived {
            let target = FormLinkTarget(form)
            choices.append(FormSendChoice(
                target: target, title: form.title, questionCount: form.questions.count,
                needsPro: FormLinkRules.needsPro(target, access: access), isNew: form.formID == newFormID,
                lastSentAt: lastSent[FormSendChoice.id(of: target)]
            ))
        }
        if includesConsents {
            choices += consents(forms, access: access, newFormID: newFormID, lastSent: lastSent)
        }
        return order(choices)
    }

    /// Her consents she can ask a client to sign: with words, not archived.
    private static func consents(
        _ forms: [CustomForm], access: FormsAccess, newFormID: UUID?, lastSent: [String: Date]
    ) -> [FormSendChoice] {
        forms.filter { $0.kind == .consent && FormLinkRules.canPublish($0) && !$0.isArchived }.map { form in
            let target = FormLinkTarget(form)
            return FormSendChoice(
                target: target, title: form.title, questionCount: 0,
                needsPro: FormLinkRules.needsPro(target, access: access), isNew: form.formID == newFormID,
                lastSentAt: lastSent[FormSendChoice.id(of: target)], isConsent: true,
                asksSelfie: form.consent?.asksSelfie == true
            )
        }
    }

    /// The one she just made first.
    private static func order(_ choices: [FormSendChoice]) -> [FormSendChoice] {
        choices.filter(\.isNew) + choices.filter { !$0.isNew }
    }

    // MARK: - Recently sent (D188, A4)

    /// How many forms "Recently sent" shows at most.
    static let recentLimit = 3

    /// When she last sent each form to anyone: its newest link that the server confirmed, keyed by choice id.
    static func lastSent(_ links: [FormLink]) -> [String: Date] {
        var latest: [String: Date] = [:]
        for link in links where !link.isPending {
            let id = FormSendChoice.id(of: link.target)
            latest[id] = max(latest[id] ?? .distantPast, link.createdAt)
        }
        return latest
    }

    /// "Recently sent": the forms she sent most recently, the latest first, at most three. The one she just made is not
    /// among them: it is already first with "New".
    static func recent(_ choices: [FormSendChoice]) -> [FormSendChoice] {
        let sent = choices.filter { !$0.isNew && $0.lastSentAt != nil }
        let ordered = sent.sorted { ($0.lastSentAt ?? .distantPast, $1.id) > ($1.lastSentAt ?? .distantPast, $0.id) }
        return Array(ordered.prefix(recentLimit))
    }

    /// "All": every other form, in the list's own order.
    static func others(_ choices: [FormSendChoice]) -> [FormSendChoice] {
        let recentIDs = Set(recent(choices).map(\.id))
        return choices.filter { !recentIDs.contains($0.id) }
    }

    /// The form she just made ("Create new form" comes back with it chosen) or the one she had chosen: nil when it is
    /// not offered, never another in its place. With none asked for, her first own form she can send, else the first
    /// one (the prototype opens on her own form with Pro, on the health form without).
    static func preselected(in choices: [FormSendChoice], preferredID: String?) -> FormSendChoice? {
        if let preferredID { return choices.first { $0.id == preferredID } }
        return choices.first { $0.title != nil && !$0.needsPro } ?? choices.first
    }
}
