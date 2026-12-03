//
//  FilterMenu.swift
//  BelloHub
//

import SwiftUI

/// The one filter of a timeline or a grid (D161): a native menu that says "Filter" while everything shows and names the
/// chosen kind, in the accent color, while something is left out. The system draws the list and its check mark.
struct FilterMenu<Value: Hashable>: View {
    @Binding var selection: Value
    /// The choice that leaves nothing out, first in the list.
    let all: Value
    /// The other choices, in their order.
    let options: [Value]
    let label: (Value) -> Text
    let identifier: String
    /// "clientRecord.photos.filter.before": one per choice, for the UI tests.
    let optionIdentifier: (Value) -> String

    @Environment(\.isOnMist) private var isOnMist

    private var isFiltering: Bool { selection != all }

    private var accent: Color { isOnMist ? Palette.roseDeepText : Palette.accent }

    var body: some View {
        Menu {
            Picker(selection: $selection) {
                ForEach([all] + options, id: \.self) { option in
                    label(option)
                        .tag(option)
                        .accessibilityIdentifier(optionIdentifier(option))
                }
            } label: {
                Text("common.filter")
            }
            .pickerStyle(.inline)
        } label: {
            Label {
                isFiltering ? label(selection) : Text("common.filter")
            } icon: {
                Image(icon: .filter)
            }
            .font(Typography.metaStrong)
            .foregroundStyle(isFiltering ? accent : Palette.ink2)
            .multilineTextAlignment(.leading)
            .frame(minHeight: Spacing.touchTarget)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(Text("common.filter"))
        .accessibilityValue(label(selection))
        .accessibilityIdentifier(identifier)
    }
}

#if DEBUG
#Preview {
    @Previewable @State var choice = 0
    FilterMenu(
        selection: $choice, all: 0, options: [1, 2], label: { Text(verbatim: "Kind \($0)") },
        identifier: "preview.filter", optionIdentifier: { "preview.filter.\($0)" }
    )
    .padding()
    .background(Palette.bg)
}
#endif
