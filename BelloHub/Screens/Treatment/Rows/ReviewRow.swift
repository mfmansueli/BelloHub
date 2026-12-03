//
//  ReviewRow.swift
//  BelloHub
//

import SwiftUI

/// One field the dictation filled, on the line of the review (D163, R10): its name, what was understood, and "Use" or
/// "Don't use" as a list with a check, "Use" chosen to start. A value she does not use is struck through and said so,
/// never only greyed. Editing happens on the form afterwards, where every field is edited the same way (D129d).
struct ReviewRow: View {
    let proposal: ReviewProposal
    var isLast = false
    let onUse: (Bool) -> Void

    @Environment(\.locale) private var locale

    private var identifier: String { "treatmentFlow.review.card.\(proposal.field.key)" }
    private var isUsed: Bool { proposal.finalValue != nil }

    var body: some View {
        TimelineRow(dot: isUsed ? .area(.clients) : .hollow, isLast: isLast) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(verbatim: proposal.field.name).font(Typography.meta).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(spoken: shownText, locale: locale).font(Typography.bodyStrong)
                    .foregroundStyle(isUsed ? Palette.ink : Palette.ink2)
                    .strikethrough(!isUsed)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityValue(isUsed ? Text(verbatim: "") : Text("treatmentFlow.review.dontUse"))
                    .accessibilityIdentifier("\(identifier).value")
                choices
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier(identifier)
        }
    }

    private var choices: some View {
        ListCard(dividerInset: Spacing.md) {
            OptionCheckRow(title: word("treatmentFlow.review.use", "Use"), isOn: isUsed) { onUse(true) }
                .padding(.horizontal, Spacing.md)
                .accessibilityIdentifier("\(identifier).keep")
            OptionCheckRow(title: word("treatmentFlow.review.dontUse", "Don't use"), isOn: !isUsed) { onUse(false) }
                .padding(.horizontal, Spacing.md)
                .accessibilityIdentifier("\(identifier).drop")
        }
        .environment(\.isOnMist, false)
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
