//
//  FormSendBatchRules.swift
//  BelloHub
//

import Foundation

/// The record's Send (F8a, D250), with no IO: from a client's record she ticks several forms and consents, and one
/// message takes every link to her chat. What starts ticked is what "Before you start" would ask for (D247): the
/// health form when the client has none or it is due for an update, and the consent the service of her next visit
/// suggests when she has not signed it, or a newer version asks again. Never one that needs Pro: that one is hers to
/// tick, and the plan opens.
enum FormSendBatchRules {
    /// The record's Send with nothing chosen beforehand ticks several, and so does its "Ask for a signature" (F8a, #5):
    /// the same sheet, her consents only. A sheet opened on one form, on a link, from a care row or from Forms (which
    /// asks "Who is it for?") sends one, as before.
    static func isBatch(
        context: FormSendContext, purpose: FormSendPurpose, linkID: UUID?, formID: UUID?, healthChosen: Bool
    ) -> Bool {
        context == .record && linkID == nil && formID == nil && !healthChosen
    }

    /// The choices that start ticked.
    static func ticked(_ choices: [FormSendChoice], care: BeforeVisitCare) -> Set<String> {
        var ids: Set<String> = []
        if care.health.needsAction, let health = choices.first(where: { $0.target.isHealth }) {
            ids.insert(health.id)
        }
        if let suggested = suggestedConsentID(care),
           let consent = choices.first(where: { $0.target.formID == suggested }), !consent.needsPro {
            ids.insert(consent.id)
        }
        return ids
    }

    /// The consent the service suggests, when it needs the client's signature.
    static func suggestedConsentID(_ care: BeforeVisitCare) -> UUID? {
        care.consents.first { $0.isSuggested && $0.state.needsAction }?.form.formID
    }

    /// The service's consent, in any state: its row says "Suggested for the service".
    static func isSuggested(_ choice: FormSendChoice, care: BeforeVisitCare?) -> Bool {
        guard let formID = choice.target.formID else { return false }
        return care?.consents.contains { $0.isSuggested && $0.form.formID == formID } ?? false
    }

    /// What the list shows: the ticked ones first, in the list's order (the health form, then hers), then "Other",
    /// which opens the rest. With nothing ticked at the start, every choice shows.
    static func shown(_ choices: [FormSendChoice], ticked: Set<String>, showsEvery: Bool) -> [FormSendChoice] {
        let first = choices.filter { ticked.contains($0.id) }
        guard showsEvery || first.isEmpty else { return first }
        return first + choices.filter { !ticked.contains($0.id) }
    }

    /// "Other" is there while some choices are hidden.
    static func offersOther(_ choices: [FormSendChoice], ticked: Set<String>, showsEvery: Bool) -> Bool {
        shown(choices, ticked: ticked, showsEvery: showsEvery).count < choices.count
    }

    /// The ticked choices in the order the message lists them.
    static func sending(_ choices: [FormSendChoice], ticked: Set<String>) -> [FormSendChoice] {
        choices.filter { ticked.contains($0.id) }
    }
}
