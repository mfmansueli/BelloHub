//
//  FormsHealthRow.swift
//  BelloHub
//

import SwiftUI

/// The health form, the first row of "Your forms" (D163, F2): always free, with the version she asks today.
struct FormsHealthRow: View {
    /// Nil until it is read.
    let version: Int?
    let action: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        Button(action: action) {
            SettingsRow(
                icon: .shield, area: .forms, title: Text("forms.health.title"), subtitle: Text(verbatim: subtitle),
                showsChevron: true
            )
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("forms.healthRow")
    }

    private var subtitle: String {
        let free = LocalizedStringResource("formSend.choice.free").resolved(in: locale)
        guard let version else { return free }
        return [
            free,
            LocalizedStringResource("forms.health.version", defaultValue: "version \(version)").resolved(in: locale)
        ].joined(separator: " · ")
    }
}
