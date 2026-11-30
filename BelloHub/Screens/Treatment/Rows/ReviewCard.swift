//
//  ReviewCard.swift
//  BelloHub
//

import SwiftUI

/// One field the dictation filled, in the review (the approved prototype): its name, what was understood, and "Use" or
/// "Don't use" as two chips, "Use" chosen to start. A value she does not use is struck through and said so, never only
/// greyed. Editing happens on the form afterwards, where every field is edited the same way (D129d).
struct ReviewCard: View {
    let proposal: ReviewProposal
    let onUse: (Bool) -> Void

    @Environment(\.locale) private var locale

    private var identifier: String { "treatmentFlow.review.card.\(proposal.field.key)" }
    private var isUsed: Bool { proposal.finalValue != nil }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(verbatim: proposal.field.name).font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(spoken: shownText, locale: locale).font(Typography.bodyStrong)
                .foregroundStyle(isUsed ? Palette.ink : Palette.ink2)
                .strikethrough(!isUsed)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityValue(isUsed ? Text(verbatim: "") : Text("treatmentFlow.review.dontUse"))
                .accessibilityIdentifier("\(identifier).value")
            FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
                Button { onUse(true) } label: { Text("treatmentFlow.review.use") }
                    .buttonStyle(.belloChip(selected: isUsed))
                    .accessibilityAddTraits(isUsed ? .isSelected : [])
                    .accessibilityIdentifier("\(identifier).keep")
                Button { onUse(false) } label: { Text("treatmentFlow.review.dontUse") }
                    .buttonStyle(.belloChip(selected: !isUsed))
                    .accessibilityAddTraits(isUsed ? [] : .isSelected)
                    .accessibilityIdentifier("\(identifier).drop")
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(identifier)
    }

    private var shownText: String {
        TreatmentAnswerFormat.display(
            proposal.shownValue, input: proposal.field.input, yes: word("health.answer.yes", "Yes"),
            no: word("health.answer.no", "No"), locale: locale
        )
    }

    private func word(_ key: StaticString, _ fallback: String.LocalizationValue) -> String {
        LocalizedStringResource(key, defaultValue: fallback).resolved(in: locale)
    }
}
