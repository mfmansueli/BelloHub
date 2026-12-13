//
//  ServiceOptionsSection.swift
//  BelloHub
//

import SwiftUI

/// "Options" in the service form (D183): the choices inside one service, such as a body area, a hair length or a
/// massage length, each with its own time and price. A row opens the option; "Add option" opens a new one. With two or
/// more options she sets whether the client picks one or one or more (then times and prices add up). While a service
/// has options its own length row hides and the price card reads "From" the lowest option (E7). An option without a
/// value while the page shows values carries the "No price yet" chip (`ServiceValue`, D258). The section is drawn
/// once she added it through "Add to service" (E11); "Remove" at its end takes the options away again. Everything else
/// in the form (follow-up, photos, aftercare, patch test) applies to every option.
///
/// Identifiers: `serviceEditor.options`, rows `serviceEditor.option.<index>`, `serviceEditor.options.more`,
/// `serviceEditor.addOptionButton`, `serviceEditor.optionChoiceMenu`, `serviceEditor.options.remove`.
struct ServiceOptionsSection: View {
    @Binding var draft: ServiceDraft
    let formatters: Formatters
    let onRemove: () -> Void

    @State private var editing: ServiceOptionEditorMode?
    @State private var showsAll = false
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader("services.options.title", placement: .inline)
            ListCard(dividerInset: Spacing.md) {
                optionRows
                if ServiceOptionFormRules.canAdd(to: draft.options) { addRow }
            }
            // `.contain` keeps each row's own identifier: on a plain container this one would replace them.
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("serviceEditor.options")
            if draft.options.isEmpty {
                Text("services.options.emptyHint").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
            if draft.options.count > 1 { choice }
            Button(role: .destructive, action: onRemove) { Text("common.remove") }
                .buttonStyle(.belloLink)
                .accessibilityLabel(Text("services.options.remove"))
                .accessibilityIdentifier("serviceEditor.options.remove")
        }
        .belloSheet(item: $editing) { mode in
            ServiceOptionSheet(
                mode: mode, options: draft.options, display: draft.priceDisplay, formatters: formatters
            ) { options in
                draft.options = options
                draft = ServiceRules.fittingOptions(draft)
            }
        }
    }

    // MARK: - Parts

    @ViewBuilder
    private var optionRows: some View {
        let visible = ServiceOptionFormRules.visible(draft.options, showsAll: showsAll)
        ForEach(Array(visible.shown.enumerated()), id: \.element.id) { index, option in
            Button { editing = .edit(option) } label: { optionLabel(option) }
                .buttonStyle(.belloRow)
                .accessibilityIdentifier("serviceEditor.option.\(index)")
        }
        if visible.hidden > 0 {
            Button { showsAll = true } label: {
                Text(spoken: LocalizedStringResource(
                    "services.options.more", defaultValue: "\(visible.hidden) more options"
                ), locale: locale)
                .font(Typography.body).foregroundStyle(Palette.ink2)
                .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
                .padding(.horizontal, Spacing.md)
                .contentShape(Rectangle())
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("serviceEditor.options.more")
        }
    }

    private func optionLabel(_ option: ServiceOption) -> some View {
        // The shared pair (check-ui-patterns rule 10). The option's name leads in ink and its time and price follow in
        // ink2, as drawn (canvas I), so each text sets its own color.
        LabeledValueRow(label: Text(verbatim: option.name).foregroundStyle(Palette.ink)) {
            VStack(alignment: .trailing, spacing: Spacing.xs) {
                Text(verbatim: details(of: option)).foregroundStyle(Palette.ink2)
                if ServiceValue.isMissing(option, display: draft.priceDisplay) { StatusChip.valueMissing }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var addRow: some View {
        Button { editing = .add } label: {
            Label { Text("services.options.add") } icon: { Image(icon: .plus) }
                .font(Typography.bodyStrong).foregroundStyle(Palette.roseText)
                .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                .padding(.horizontal, Spacing.md)
                .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("serviceEditor.addOptionButton")
    }

    private var choice: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ListCard(dividerInset: Spacing.md) {
                MenuRow(
                    title: "services.options.choice", selection: $draft.optionChoice,
                    value: draft.optionChoice.label.resolved(in: locale)
                ) {
                    ForEach(OptionChoice.allCases) { choice in Text(choice.label.resolved(in: locale)).tag(choice) }
                }
                .padding(.horizontal, Spacing.md)
                .accessibilityIdentifier("serviceEditor.optionChoiceMenu")
            }
            Text("services.options.choice.hint").font(Typography.footnote).foregroundStyle(Palette.ink2)
        }
    }

    // MARK: - Text

    /// "15 min · $60", or just the length when the option has no price.
    private func details(of option: ServiceOption) -> String {
        ([formatters.minutes(option.minutes)] + [option.priceAmount.map(formatters.money)].compactMap { $0 })
            .joined(separator: " · ")
    }
}
