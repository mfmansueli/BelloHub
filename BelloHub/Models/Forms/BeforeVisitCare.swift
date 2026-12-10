//
//  BeforeVisitCare.swift
//  BelloHub
//

import Foundation

/// What may be missing before a visit (forms plan P8, canvas F13, F15a, F15b, D246, D247), with no IO: the client's
/// health form (none yet, current, or old enough to ask for an update) and the consents worth her attention: the one
/// her service suggests first (F18), in any state, then her other consents the client has not signed, or signed in a
/// version older than one that asks again. Only suggestions: nothing here ever stops a booking or a visit (D16), and
/// it says nothing about the client's health, only what her own records hold.
struct BeforeVisitCare: Equatable, Sendable {
    enum Health: Equatable, Sendable {
        /// No health form on record.
        case missing
        case current(answeredAt: Date)
        /// Older than "Ask again every" (`HealthFormTemplateRules.suggestsUpdate`).
        case update(answeredAt: Date)

        var needsAction: Bool {
            if case .current = self { false } else { true }
        }
    }

    enum ConsentState: Equatable, Sendable {
        case unsigned
        /// F15b: she saved a later version that asks the client to sign again; the old signature stays kept.
        case newVersion(signedVersion: Int, signedAt: Date)
        case signed(signedAt: Date)

        var needsAction: Bool {
            if case .signed = self { false } else { true }
        }
    }

    struct Consent: Identifiable, Equatable, Sendable {
        /// The current version, the one she would ask for now.
        let form: CustomForm
        let state: ConsentState
        /// The consent her service suggests (F18).
        let isSuggested: Bool

        var id: UUID { form.formID }
    }

    /// What the vault holds, read for one client and one service.
    struct Input: Sendable {
        var service: Service?
        /// Every stored version of her forms.
        var versions: [CustomForm] = []
        var records: [ConsentRecord] = []
        /// When the client last gave her health history (`HealthFormTemplateRules.lastHealthFormDate`).
        var healthAnsweredAt: Date?
        var reviewMonths = HealthFormTemplateRules.defaultReviewMonths
    }

    let health: Health
    /// The suggested one first, then the others in her library's order.
    let consents: [Consent]

    /// The consents with something to do: not signed, or a new version to sign.
    var actionable: [Consent] { consents.filter(\.state.needsAction) }

    static let empty = BeforeVisitCare(health: .missing, consents: [])

    static func make(_ input: Input, now: Date, calendar: Calendar) -> BeforeVisitCare {
        let offered = ClientModeEntryRules.offered(CustomFormRules.currentVersions(of: input.versions), kind: .consent)
        // An archived or deleted consent is not offered, so a service pointing at one suggests nothing.
        let suggestedID = input.service?.suggestedConsentID.flatMap { id in
            offered.contains { $0.formID == id } ? id : nil
        }
        let consents = offered.compactMap { form -> Consent? in
            let state = state(of: form, input: input)
            let isSuggested = form.formID == suggestedID
            guard isSuggested || state.needsAction else { return nil }
            return Consent(form: form, state: state, isSuggested: isSuggested)
        }
        return BeforeVisitCare(
            health: health(input, now: now, calendar: calendar),
            consents: consents.filter(\.isSuggested) + consents.filter { !$0.isSuggested }
        )
    }

    static func health(_ input: Input, now: Date, calendar: Calendar) -> Health {
        guard let answered = input.healthAnsweredAt else { return .missing }
        let isDue = HealthFormTemplateRules.suggestsUpdate(
            signedAt: answered, months: input.reviewMonths, now: now, calendar: calendar
        )
        return isDue ? .update(answeredAt: answered) : .current(answeredAt: answered)
    }

    /// The client's last signature of this consent, by link or here: the highest version, the latest on a tie.
    static func state(of form: CustomForm, input: Input) -> ConsentState {
        let signed = input.records.filter { $0.isSigned && $0.consentFormID == form.formID }
        let last = signed.max { left, right in
            (left.textVersion ?? 0, left.effectiveDate) < (right.textVersion ?? 0, right.effectiveDate)
        }
        guard let last else { return .unsigned }
        let version = last.textVersion ?? 0
        let versions = input.versions.filter { $0.formID == form.formID }
        guard ConsentVersionRules.asksNewSignature(signedVersion: version, versions: versions) else {
            return .signed(signedAt: last.effectiveDate)
        }
        return .newVersion(signedVersion: version, signedAt: last.effectiveDate)
    }
}
