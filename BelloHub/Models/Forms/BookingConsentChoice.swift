//
//  BookingConsentChoice.swift
//  BelloHub
//

import Foundation

/// Which consent her booking page asks a client to sign right after the health form (forms plan G7, D200), with no IO.
/// Only when her record template asks for a consent form (`IntakeItem.consentForm`) for one of her professions, and
/// only one of her consents by link: the current version of the one she changed last, not archived, with words. Bello
/// Hub writes no consent text (D55): nil when she has none. The server serves it only while she has Pro.
enum BookingConsentChoice {
    static func consent(
        template: RecordTemplate?, professions: [ProfessionID], forms: [CustomForm]
    ) -> PublicConsent? {
        guard let template, professions.contains(where: { template.isIntakeOn(.consentForm, for: $0) }) else {
            return nil
        }
        return CustomFormRules.currentVersions(of: forms)
            .filter { $0.kind == .consent && !$0.isArchived }
            .sorted { ($0.updatedAt, $0.formID.uuidString) > ($1.updatedAt, $1.formID.uuidString) }
            .lazy.compactMap(PublicConsent.init)
            .first
    }
}
