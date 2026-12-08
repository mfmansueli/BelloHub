//
//  FormsWording+Health.swift
//  BelloHub
//

import Foundation

/// The health form's line, the same on its row in the library and on its detail (D163, A19-detalhe).
extension FormsWording {
    /// "Free · version 3"; only "Free" until the version is read.
    static func healthSummary(version: Int?, locale: Locale) -> String {
        let free = LocalizedStringResource("formSend.choice.free").resolved(in: locale)
        guard let version else { return free }
        return [
            free,
            LocalizedStringResource("forms.health.version", defaultValue: "version \(version)").resolved(in: locale)
        ].joined(separator: " · ")
    }
}
