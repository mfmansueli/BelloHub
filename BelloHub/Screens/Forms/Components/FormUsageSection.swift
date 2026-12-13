//
//  FormUsageSection.swift
//  BelloHub
//

import SwiftUI

/// "Usage" on every form's detail (F6, A19-detalhe, D219): answered or signed, waiting and expired, one row each.
/// The same block on her forms, her consents and the health form.
struct FormUsageSection: View {
    let usage: FormUsage
    /// A consent says "Signed" where a form says "Answered".
    var isConsent = false

    @Environment(\.locale) private var locale

    var body: some View {
        SettingsSection(title: "forms.detail.usage") {
            ListCard {
                LabeledValueRow(
                    isConsent ? "forms.detail.usage.signed" : "forms.detail.usage.answered",
                    verbatim: number(usage.done)
                )
                LabeledValueRow("forms.detail.usage.waiting", verbatim: number(usage.waiting))
                LabeledValueRow("forms.detail.usage.expired", verbatim: number(usage.expired))
                if let toUpdate = usage.toUpdate {
                    LabeledValueRow("forms.detail.usage.toUpdate", verbatim: number(toUpdate))
                }
            }
            .environment(\.isOnMist, false)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("formDetail.usage")
    }

    private func number(_ value: Int) -> String {
        value.formatted(.number.locale(locale))
    }
}
