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
                title: Text("formsStart.ownForm"), showsIntelligence: showsIntelligence,
                identifier: "forms.new.ownForm", action: onOwnForm
            )
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard(cornerRadius: Radius.card)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("forms.new")
    }

    /// Side by side while both words fit whole on one line; one under the other when they would not (a long word at a
    /// large text size broke "temp|late" in the snapshots).
    private var doors: some View {
        let blank = door("formsStart.blank", icon: .plus, identifier: "forms.new.blank", action: onBlank)
        let template = door(
            "formsStart.template", icon: .document, identifier: "forms.new.template", action: onTemplate
        )
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: Spacing.sm) {
                blank
                template
            }
            VStack(spacing: Spacing.sm) {
                blank
                template
            }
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
