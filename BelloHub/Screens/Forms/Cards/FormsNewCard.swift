//
//  FormsNewCard.swift
//  BelloHub
//

import SwiftUI

/// "New form" at the top of Forms (D188, A1; canvas formularios-refino item 1): the easiest way in, always in sight
/// instead of a small + in the corner. Two doors side by side, Blank and From a template, and under them, full width,
/// her own form (a photo, a PDF or a Word file she already uses). The first time, the same card invites her: what a
/// form is for and where its answers land. Without Pro the doors say so and open the Pro sheet (D121), never a dead
/// button. The own-form door is the import's own button (F5, `IntelligenceButton`).
struct FormsNewCard: View {
    /// She has no form yet: the card is the invitation.
    let isFirst: Bool
    let needsPro: Bool
    let onBlank: () -> Void
    let onTemplate: () -> Void
    let onOwnForm: () -> Void
    /// The own-form door names Apple Intelligence where this iPhone can use it for the import (D189).
    var showsIntelligence = false

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(isFirst ? LocalizedStringKey("formsStart.first.title") : "formsStart.title")
                    .font(Typography.title)
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(isFirst ? LocalizedStringKey("formsStart.first.message") : "formsStart.message")
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                if needsPro { LabelBadge(text: Text("forms.pro.badge"), isQuiet: true, icon: .lock) }
            }
            .fixedSize(horizontal: false, vertical: true)
            doors
            IntelligenceButton(
                title: LocalizedStringResource("formsStart.ownForm").resolved(in: locale),
                showsIntelligence: showsIntelligence, identifier: "forms.new.ownForm", action: onOwnForm
            )
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard(cornerRadius: Radius.card)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("forms.new")
    }

    /// Side by side while both labels fit whole on one line in half the width each; one under the other when they
    /// would not. A `ViewThatFits` of an HStack measured the two labels' sum, then gave each door half: Turkish
    /// "Şablondan" broke as "Şablon|dan" at a large text size (FormDoors snapshots). `FittingRow` measures the widest
    /// door twice, as the doors are drawn.
    private var doors: some View {
        FittingRow(spacing: Spacing.sm, fillsWidth: true) {
            door("formsStart.blank", icon: .plus, identifier: "forms.new.blank", action: onBlank)
            door("formsStart.template", icon: .document, identifier: "forms.new.template", action: onTemplate)
        }
    }

    private func door(
        _ title: LocalizedStringKey, icon: Icon, identifier: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label { Text(title) } icon: { Image(icon: icon) }
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.belloSecondary)
        .accessibilityIdentifier(identifier)
    }
}
