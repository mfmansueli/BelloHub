//
//  FormsNewConsentRow.swift
//  BelloHub
//

import SwiftUI

/// "New consent" (D188 G): a consent signed by link, from her own words. The last row of her forms, and of the
/// health form's card while she has no form yet (ConsentByLinkUITests, 2026-12-06: with no form the row was nowhere,
/// so her first consent could only come from importing paper). The import (F5) brings one from her paper too.
struct FormsNewConsentRow: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            SettingsRow(
                icon: .signature, area: .forms, title: Text("consentEditor.new"),
                subtitle: Text("consentEditor.new.hint"), showsChevron: true
            )
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("forms.newConsent")
    }
}
