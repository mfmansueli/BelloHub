//
//  FormsCreateButtons.swift
//  BelloHub
//

import SwiftUI

/// The top of Forms and consents (F1, D218): "New form" and "New consent" side by side, each opening the gallery
/// (A20a), and under them, full width, the one door to her own paper (F5, `IntelligenceButton`, with Apple Intelligence
/// where the iPhone has it), a native menu of where the paper comes from (F1-ia, D225). Without Pro the two buttons
/// show a lock and still open the gallery, which is free to look at; making one opens the Pro sheet (D121).
struct FormsCreateButtons: View {
    let needsPro: Bool
    /// The paper door names Apple Intelligence where this iPhone can use it for the import (D189).
    let showsIntelligence: Bool
    let onForm: () -> Void
    let onConsent: () -> Void
    var canScan = true
    let onPaper: (FormImportStart) -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(spacing: Spacing.sm) {
            // Side by side while both labels fit whole in half the width each; one under the other when they would
            // not (`FittingRow` measures the widest, as the FormDoors snapshots asked for).
            FittingRow(spacing: Spacing.sm, fillsWidth: true) {
                button("forms.create.form", identifier: "forms.create.form", action: onForm)
                button("forms.create.consent", identifier: "forms.create.consent", action: onConsent)
            }
            IntelligenceButton(
                title: LocalizedStringResource("formsStart.ownForm").resolved(in: locale),
                detail: LocalizedStringResource("formsStart.ownForm.detail").resolved(in: locale),
                showsIntelligence: showsIntelligence, identifier: "forms.new.ownForm"
            ) {
                FormImportSourceMenuItems(canScan: canScan, onPick: onPaper)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("forms.create")
    }

    private func button(
        _ title: LocalizedStringKey, identifier: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label { Text(title) } icon: { Image(icon: needsPro ? .lock : .plus) }
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.belloSecondary)
        .accessibilityHint(needsPro ? Text("forms.pro.badge") : Text(verbatim: ""))
        .accessibilityIdentifier(identifier)
    }
}
