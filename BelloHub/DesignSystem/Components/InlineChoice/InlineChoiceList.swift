//
//  InlineChoiceList.swift
//  BelloHub
//

import SwiftUI

/// A checked list in place (More canvas R6, D274): every option a row (`InlineChoiceRow`) in one card, a check on the
/// chosen ones. One choice or several: the caller owns the selection and the rule behind it (who decides what a tap
/// does stays where it was); this view only draws. The D187 segmented control stays for 2 to 4 short options.
struct InlineChoiceList<Option: Identifiable>: View {
    let options: [Option]
    let isSelected: (Option) -> Bool
    let title: (Option) -> Text
    var subtitle: (Option) -> Text? = { _ in nil }
    var icon: (Option) -> Icon? = { _ in nil }
    var area: IconTile.Area = .rest
    let identifier: (Option) -> String
    let onSelect: (Option) -> Void

    var body: some View {
        ListCard(dividerInset: Spacing.md) {
            ForEach(options) { option in
                InlineChoiceRow(
                    title: title(option), subtitle: subtitle(option), icon: icon(option), area: area,
                    isSelected: isSelected(option), identifier: identifier(option)
                ) { onSelect(option) }
            }
        }
    }
}

#if DEBUG
private struct PreviewOption: Identifiable {
    let id: String
}

#Preview {
    @Previewable @State var chosen = "studio"
    InlineChoiceList(
        options: [PreviewOption(id: "studio"), PreviewOption(id: "home"), PreviewOption(id: "both")],
        isSelected: { $0.id == chosen }, title: { Text(verbatim: $0.id.capitalized) },
        subtitle: { $0.id == "home" ? Text(verbatim: "You go to your clients") : nil },
        identifier: { "preview.\($0.id)" }, onSelect: { chosen = $0.id }
    )
    .padding()
    .background(Palette.bg)
}
#endif
