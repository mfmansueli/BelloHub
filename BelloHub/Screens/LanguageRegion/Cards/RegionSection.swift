//
//  RegionSection.swift
//  BelloHub
//

import SwiftUI

/// The business region (D108), as the shared `RegionChoiceRow`. Choosing one takes its defaults
/// (`LanguageRegionRules.choosing`); nothing is stored until Save.
struct RegionSection: View {
    let viewModel: LanguageRegionViewModel

    var body: some View {
        RegionChoiceRow(
            title: LocalizedStringResource("languageRegion.section.region"), presets: viewModel.presets,
            selectedCode: viewModel.draft.regionCode, identifier: "languageRegion.regionRow",
            listPrefix: "languageRegion.region", onChoose: viewModel.choose
        )
    }
}
