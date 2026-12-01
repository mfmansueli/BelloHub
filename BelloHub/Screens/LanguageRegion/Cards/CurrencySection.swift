//
//  CurrencySection.swift
//  BelloHub
//

import SwiftUI

/// The currency of her prices: one row that pushes the currencies of the region presets and hers (D108: more than
/// five, so a list, not a menu; `LanguageRegionRules.currencyOptions`).
struct CurrencySection: View {
    let viewModel: LanguageRegionViewModel

    @Environment(\.locale) private var locale

    var body: some View {
        SettingsSection(
            title: "languageRegion.section.currency", subtitle: "languageRegion.section.currency.subtitle"
        ) {
            ListCard(dividerInset: Spacing.md) {
                ChoiceLink(
                    title: LocalizedStringResource("languageRegion.currency"),
                    value: label(viewModel.draft.currencyCode),
                    identifier: "languageRegion.currencyMenu"
                ) {
                    list
                }
            }
        }
    }

    private var list: some View {
        ChoiceListView(
            title: LocalizedStringResource("languageRegion.currency"),
            options: viewModel.currencyOptions.map {
                ChoiceOption(id: $0, title: name($0), subtitle: $0, identifier: $0)
            },
            selection: .single(Binding(
                get: { viewModel.draft.currencyCode },
                set: { code in if let code { viewModel.setCurrency(code) } }
            )),
            idPrefix: "languageRegion.currency"
        )
    }

    private func name(_ code: String) -> String {
        locale.localizedString(forCurrencyCode: code) ?? code
    }

    /// "EUR · Euro".
    private func label(_ code: String) -> String {
        "\(code) · \(name(code))"
    }
}
