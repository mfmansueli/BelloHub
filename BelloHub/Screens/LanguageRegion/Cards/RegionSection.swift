//
//  RegionSection.swift
//  BelloHub
//

import SwiftUI

/// The business region (D108): one row with the region's name that pushes the searchable list of the presets
/// (docs/16-MARKETS.md), each with its language and currency. Choosing one takes its defaults
/// (`LanguageRegionRules.choosing`); nothing is stored until Save.
struct RegionSection: View {
    let viewModel: LanguageRegionViewModel

    @Environment(\.locale) private var locale

    var body: some View {
        ListCard(dividerInset: Spacing.md) {
            ChoiceLink(
                title: LocalizedStringResource("languageRegion.section.region"),
                value: name(viewModel.draft.regionCode),
                identifier: "languageRegion.regionRow"
            ) {
                list
            }
        }
    }

    private var list: some View {
        ChoiceListView(
            title: LocalizedStringResource("languageRegion.section.region"),
            options: viewModel.presets.map {
                ChoiceOption(id: $0.code, title: name($0.code), subtitle: subtitle($0), identifier: $0.code)
            },
            selection: .single(Binding(
                get: { viewModel.draft.regionCode },
                set: { code in
                    if let preset = viewModel.presets.first(where: { $0.code == code }) { viewModel.choose(preset) }
                }
            )),
            idPrefix: "languageRegion.region"
        )
    }

    private func name(_ code: String) -> String {
        locale.localizedString(forRegionCode: code) ?? code
    }

    /// "Deutsch · EUR": what the region sets.
    private func subtitle(_ preset: RegionPreset) -> String {
        let language = AppLocalization(rawValue: preset.defaultLocalization)?.nativeName ?? preset.defaultLocalization
        return "\(language) · \(preset.defaultCurrency)"
    }
}
