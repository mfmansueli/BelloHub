//
//  FormBuilderAddTiles.swift
//  BelloHub
//

import SwiftUI

/// What a form with no question yet offers under its name (D188, B1 to B3; canvas formularios-refino item 3, "Start
/// with no warning"): the three things she can ask for, each with its icon and color, and one line saying the order
/// changes later. No ready-made questions: whoever picked Blank already knows what to ask.
struct FormBuilderAddTiles: View {
    let viewModel: FormBuilderViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader(
                title: Text("formBuilder.tile.title"), placement: .inline, identifier: "formBuilder.add.title"
            )
            ListCard {
                ForEach(FormItemKind.tiles, id: \.self) { item in
                    Button { viewModel.add(item) } label: {
                        SettingsRow(
                            icon: item.icon, area: item.area, title: Text(item.title),
                            subtitle: item.detail.map { Text($0) }, showsChevron: true
                        )
                    }
                    .buttonStyle(.belloRow)
                    .disabled(!viewModel.canAdd(item))
                    .accessibilityIdentifier(item.identifier)
                }
            }
            .environment(\.isOnMist, false)
            Text("formBuilder.tile.footer")
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
