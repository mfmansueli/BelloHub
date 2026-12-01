//
//  RegionChoiceRow.swift
//  BelloHub
//

import SwiftUI

/// The business region (D108): one row with the country's name that pushes the searchable list of the presets
/// (docs/16-MARKETS.md), each with its language and currency. Language and region and the setup's "Where do you see
/// clients?" step share it (D115), so choosing a country looks and reads the same in both. It must sit on a
/// `NavigationStack` (the setup keeps one without a bar).
struct RegionChoiceRow: View {
    let title: LocalizedStringResource
    let presets: [RegionPreset]
    let selectedCode: String
    /// The row's identifier; the list's rows are `<listPrefix>.<code>`.
    let identifier: String
    let listPrefix: String
    let onChoose: (RegionPreset) -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        ListCard(dividerInset: Spacing.md) {
            ChoiceLink(title: title, value: name(selectedCode), identifier: identifier) {
                list
            }
        }
    }

    private var list: some View {
        ChoiceListView(
            title: title,
            options: presets.map {
                ChoiceOption(id: $0.code, title: name($0.code), subtitle: subtitle($0), identifier: $0.code)
            },
            selection: .single(Binding(
                get: { selectedCode },
                set: { code in
                    if let preset = presets.first(where: { $0.code == code }) { onChoose(preset) }
                }
            )),
            idPrefix: listPrefix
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
