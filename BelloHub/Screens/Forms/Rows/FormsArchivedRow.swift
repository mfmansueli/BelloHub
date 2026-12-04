//
//  FormsArchivedRow.swift
//  BelloHub
//

import SwiftUI

/// The forms she archived: the last row of "Your forms" (D163, F2), with how many.
struct FormsArchivedRow: View {
    let count: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            SettingsRow(
                icon: .archive, area: .forms,
                title: Text(LocalizedStringResource("forms.archived.see", defaultValue: "See archived (\(count))")),
                showsChevron: true
            )
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("forms.archivedLink")
    }
}
