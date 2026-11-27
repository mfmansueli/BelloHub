//
//  LegalNotice.swift
//  BelloHub
//

import Foundation

/// The legal texts the professional herself reads in Privacy and security: the terms of use with the data processing
/// agreement, the privacy policy and, in German, the Impressum (the provider notice of DDG § 5 and ECG § 5 / MedienG
/// § 25 for Germany and Austria, D105), bundled from `legal/<document>/` by `scripts/sync-legal-resources.py`.
/// They are the only legal texts the app carries (D55 removed the consent texts). The raw value is the folder name and
/// the bundled file prefix, so **never rename one**.
enum LegalNotice: String, CaseIterable, Identifiable, Sendable {
    case termsAndDPA = "terms-dpa"
    case privacyPolicy = "privacy-policy"
    case impressum

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .termsAndDPA: "privacy.legal.terms"
        case .privacyPolicy: "privacy.legal.privacyPolicy"
        case .impressum: "privacy.legal.impressum"
        }
    }

    /// The localizations the text is written in, or nil when it exists in all fourteen. The Impressum is German only
    /// (`ONLY_IN` of `scripts/check-legal-status.py`, which fails if the folders say otherwise).
    var writtenOnlyIn: Set<AppLocalization>? {
        switch self {
        case .termsAndDPA, .privacyPolicy: nil
        case .impressum: [.de]
        }
    }

    /// The notices Privacy and security lists in a localization, in this order: a text written only for other
    /// localizations is left out rather than shown in a language she did not choose.
    static func offered(in localization: AppLocalization) -> [Self] {
        allCases.filter { $0.writtenOnlyIn?.contains(localization) ?? true }
    }
}
