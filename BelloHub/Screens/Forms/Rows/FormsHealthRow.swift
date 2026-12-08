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
                icon: .shield, area: .forms, title: Text("forms.health.title"),
                subtitle: Text(verbatim: FormsWording.healthSummary(version: version, locale: locale)),
                showsChevron: true
            )
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("forms.healthRow")
    }
}
