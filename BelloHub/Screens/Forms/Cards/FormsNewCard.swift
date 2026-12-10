//
//  FormsNewCard.swift
//  BelloHub
//

import SwiftUI

/// The empty state of Forms and consents (F1e): the first time, what a form and a consent are, each with its own way
/// to make one (the gallery, A20a), and the door to her own paper under them. The health form stands ready to send
/// below it (`FormsLibraryList`). Without Pro it says so; the rows still open the gallery, and making one opens the
/// Pro sheet (D121), never a dead button.
struct FormsNewCard: View {
    let needsPro: Bool
    /// The paper door names Apple Intelligence where this iPhone can use it for the import (D189).
    var showsIntelligence = false
    let onForm: () -> Void
    let onConsent: () -> Void
    var canScan = true
    let onPaper: (FormImportStart) -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("formsStart.first.title")
                    .font(Typography.title)
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("formsStart.first.message")
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                if needsPro { LabelBadge(text: Text("forms.pro.badge"), isQuiet: true, icon: .lock) }
            }
            .fixedSize(horizontal: false, vertical: true)
            ListCard {
                row(
                    icon: .document, title: "forms.create.form", hint: "forms.empty.form.hint",
                    identifier: "forms.create.form", action: onForm
                )
                row(
                    icon: .signature, title: "forms.create.consent", hint: "consentEditor.new.hint",
                    identifier: "forms.create.consent", action: onConsent
                )
            }
            .environment(\.isOnMist, false)
            IntelligenceButton(
                title: LocalizedStringResource("formsStart.ownForm").resolved(in: locale),
                detail: LocalizedStringResource("formsStart.ownForm.detail").resolved(in: locale),
                showsIntelligence: showsIntelligence, identifier: "forms.new.ownForm"
            ) {
                FormImportSourceMenuItems(canScan: canScan, onPick: onPaper)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("forms.new")
    }

    private func row(
        icon: Icon, title: LocalizedStringKey, hint: LocalizedStringKey, identifier: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            SettingsRow(icon: icon, area: .forms, title: Text(title), subtitle: Text(hint), showsChevron: true)
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier(identifier)
    }
}
