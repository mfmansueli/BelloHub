//
//  ReviewRow.swift
//  BelloHub
//

import SwiftUI

/// One field the dictation filled (CV-DT6): its name, what was understood, and one check on the trailing side (checked
/// = use). A field that already held something reads before → now; a word her list does not have says it is for this
/// visit only (MR-C16). A value she does not use is struck through and said so, never only greyed. At the accessibility
/// sizes the check moves under the words, so nothing is cut (CV-DT8). Editing happens on the form afterwards (D129d).
struct ReviewRow: View {
    let proposal: ReviewProposal
    let onUse: (Bool) -> Void

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.controlSize) private var controlSize
    @Environment(\.layoutDirection) private var layoutDirection

    private var identifier: String { "treatmentFlow.review.card.\(proposal.field.key)" }
    private var isUsed: Bool { proposal.finalValue != nil }

    var body: some View {
        Button { onUse(!isUsed) } label: {
            Group {
                if dynamicTypeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        words
                        check
                    }
                } else {
                    HStack(alignment: .center, spacing: Spacing.sm) {
                        words.frame(maxWidth: .infinity, alignment: .leading)
                        check
                    }
                }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: Spacing.target(for: controlSize), alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .sensoryFeedback(.selection, trigger: isUsed)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isUsed ? .isSelected : [])
        .accessibilityIdentifier(identifier)
    }

    // MARK: - Parts

    private var words: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: proposal.field.name).font(Typography.meta).foregroundStyle(Palette.ink2)
            value
            ForEach(proposal.newWords, id: \.self) { word in
                Text(spoken: LocalizedStringResource(
                    "treatmentFlow.review.newWord", defaultValue: "New: \(word) · just this time"
                ), locale: locale)
                .font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// "Forehead → T-zone" when it replaces something, the answer alone otherwise; "· don't use" when unchecked.
    /// One attributed line, so a long answer wraps as one text.
    private var value: some View {
        var line = AttributedString()
        if let previous = proposal.previous {
            let arrow = layoutDirection == .rightToLeft ? " ← " : " → "
            var before = AttributedString(BidiIsolate.wrap(shown(previous)) + arrow)
            before.foregroundColor = Palette.ink2
            line += before
        }
        var now = AttributedString(BidiIsolate.wrap(shown(proposal.shownValue)))
        now.inlinePresentationIntent = .stronglyEmphasized
        now.foregroundColor = isUsed ? Palette.ink : Palette.ink2
        if !isUsed { now.strikethroughStyle = .single }
        line += now
        if !isUsed {
            let dontUse = word("treatmentFlow.review.dontUse", "Don't use").lowercased(with: locale)
            var mark = AttributedString(" · " + dontUse)
            mark.foregroundColor = Palette.ink2
            line += mark
        }
        // Read without the isolates around what she said and the " · " before "don't use" (W8 audit).
        return Text(line).font(Typography.body)
            .accessibilityLabel(Text(verbatim: SpokenLabel.join([String(line.characters)], locale: locale)))
            .accessibilityIdentifier("\(identifier).value")
    }

    private var check: some View {
        Image(icon: isUsed ? .checkboxChecked : .checkbox)
            .iconFont(22, weight: .regular)
            .foregroundStyle(isUsed ? Palette.accent : Palette.ink2)
            .accessibilityHidden(true)
    }

    private func shown(_ value: String) -> String {
        TreatmentAnswerFormat.display(
            value, input: proposal.field.input, yes: word("health.answer.yes", "Yes"),
            no: word("health.answer.no", "No"), locale: locale
        )
    }

    private func word(_ key: StaticString, _ fallback: String.LocalizationValue) -> String {
        LocalizedStringResource(key, defaultValue: fallback).resolved(in: locale)
    }
}

#if DEBUG
#Preview {
    let field = TreatmentFormField(key: "areas", name: "Areas", input: .choice(["Forehead", "T-zone"]), role: .generic)
    let replaced = ReviewProposal(field: field, proposed: "T-zone", previous: "Forehead", decision: .accepted)
    let new = ReviewProposal(field: field, proposed: "Chin", newWords: ["Chin"], decision: .dropped)
    ListCard {
        ReviewRow(proposal: replaced) { _ in }
        ReviewRow(proposal: new) { _ in }
    }
    .padding()
    .background(Palette.bg)
}
#endif
