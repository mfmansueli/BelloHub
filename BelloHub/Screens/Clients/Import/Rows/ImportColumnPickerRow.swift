//
//  ImportColumnPickerRow.swift
//  BelloHub
//

import SwiftUI

/// "Name" on one side and the file's column it takes on the other, the whole row one native menu (`MenuRow`): the
/// row answers, not only a 34 pt capsule (F2-16), and VoiceOver and Voice Control hear the field and then the column as
/// shown ("Phone, Mobile", F2-18). At accessibility text sizes the column moves under the field so neither is squeezed.
struct ImportColumnPickerRow: View {
    let role: ImportColumnRole
    let options: [ImportColumnOption]
    @Binding var selection: Int?
    @Environment(\.locale) private var locale

    var body: some View {
        MenuRow(title: roleTitle, selection: $selection, value: chosenColumn, titleFont: Typography.body) {
            Text("import.field.none").tag(Int?.none)
            ForEach(options) { option in
                Text(verbatim: label(for: option)).tag(Int?.some(option.index))
            }
        }
        .accessibilityIdentifier("importClients.mapping.\(role.rawValue)Picker")
        .padding(.horizontal, Spacing.md)
    }

    private var roleTitle: LocalizedStringResource {
        switch role {
        case .name: "import.field.name"
        case .lastName: "import.field.lastName"
        case .phone: "import.field.phone"
        case .email: "import.field.email"
        }
    }

    /// The column the field takes, as the menu lists it, or "None".
    private var chosenColumn: String {
        guard let option = options.first(where: { $0.index == selection }) else {
            return LocalizedStringResource("import.field.none").resolved(in: locale)
        }
        return label(for: option)
    }

    /// The title the file gives the column, or "Column 3" with the first value so an untitled column can be told apart.
    private func label(for option: ImportColumnOption) -> String {
        if let title = option.title { return BidiIsolate.wrap(title) }
        let column = String(localized: LocalizedStringResource(
            "import.column", defaultValue: "Column \(option.index + 1)"
        ).localized(in: locale))
        return option.sample.isEmpty ? column : "\(column): \(BidiIsolate.wrap(option.sample))"
    }
}
