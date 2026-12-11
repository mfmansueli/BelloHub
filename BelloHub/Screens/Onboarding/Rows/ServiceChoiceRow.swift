//
//  ServiceChoiceRow.swift
//  BelloHub
//

import SwiftUI

/// One service of the setup's list, a row of its checked list (D274; W2 decided it here: the option cards go from the
/// setup too): a tap chooses it or not, and a chosen one shows a pencil that edits its name, time and category. The
/// pencil is its own button over the row's end (VoiceOver reads "Edit, Haircut"), so the row and the pencil never take
/// each other's touch; the row keeps the pencil's place. Its category's rows sit in one card (`ServicesStepView`).
struct ServiceChoiceRow: View {
    let row: OnboardingServiceRow
    let formatters: Formatters
    let onToggle: () -> Void
    let onEdit: () -> Void

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        InlineChoiceRow(
            title: Text(verbatim: row.service.name), subtitle: subtitle, isSelected: row.isChosen,
            reservesTrailing: true, words: WordFitLayout.words(of: row.service.name),
            identifier: "onboarding.services.choice.\(row.id)", action: onToggle
        )
        .overlay(alignment: dynamicTypeSize.isAccessibilitySize ? .topTrailing : .trailing) {
            if row.isChosen { editButton }
        }
    }

    private var editButton: some View {
        Button(action: onEdit) {
            Image(icon: .pencil)
                .iconFont(17, weight: .medium)
                .foregroundStyle(Palette.roseText)
                .iconFrame(Spacing.touchTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .padding(.trailing, Spacing.xs)
        // Clean: in Arabic the system wraps the service's name in isolate marks, which VoiceOver and braille read.
        .accessibilityLabel(Text(verbatim: SpokenLabel.clean(
            LocalizedStringResource("onb.services.editLabel \(row.service.name)").resolved(in: locale)
        )))
        .accessibilityIdentifier("onboarding.services.edit.\(row.id)")
    }

    /// "90 min", or "6 options" for a service with options (canvas servicos-2026-12: "6 áreas"), and for hers
    /// "Your service · 60 min". Never a price: the setup asks none (canvas O1, D259).
    private var subtitle: Text {
        var parts: [String] = []
        if let count = row.service.options?.count, count > 0 {
            parts.append(LocalizedStringResource("onb.services.options \(count)").resolved(in: locale))
        } else {
            parts.append(formatters.minutes(row.service.minutes))
        }
        guard row.isHers else { return Text(spoken: parts.joined(separator: " · "), locale: locale) }
        let yours = LocalizedStringResource("onb.services.yourService", defaultValue: "Your service")
        let mark = Text(verbatim: yours.resolved(in: locale)).foregroundStyle(Palette.roseText)
        let values = parts.joined(separator: " · ")
        return Text("\(mark) · \(values)")
            .accessibilityLabel(Text(verbatim: SpokenLabel.join([yours.resolved(in: locale)] + parts, locale: locale)))
    }
}
