//
//  ServiceTimingSection.swift
//  BelloHub
//

import SwiftUI

/// "Extra time" in the service form (D56): prep before and clean-up after, which her agenda keeps free but clients
/// never see in the length or the price, and processing time inside the visit, while she is free for another client
/// (colour developing, a mask setting). Native menus and a switch; the processing menus appear while it is on. Most
/// services need none of it, so the section is drawn only once the service has extra time or she added it through
/// "Add to service" (E11); "Remove" at its end takes it away again.
///
/// Identifiers: `serviceEditor.timing`, `.prepMenu`, `.cleanupMenu`, `.processingToggle`, `.processingMenu`,
/// `.processingStartMenu`, `.timing.remove`.
struct ServiceTimingSection: View {
    @Binding var draft: ServiceDraft
    let formatters: Formatters
    let onRemove: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader("services.timing.title", placement: .inline)
                .accessibilityIdentifier("serviceEditor.timing")
            ListCard(dividerInset: Spacing.md) {
                menuRow("services.timing.prep", selection: $draft.prepMinutes,
                        options: ServiceRules.extraMinuteOptions(including: draft.prepMinutes),
                        identifier: "serviceEditor.prepMenu")
                menuRow("services.timing.cleanup", selection: $draft.cleanupMinutes,
                        options: ServiceRules.extraMinuteOptions(including: draft.cleanupMinutes),
                        identifier: "serviceEditor.cleanupMenu")
                ToggleRow(
                    title: text("services.timing.processing"), subtitle: text("services.timing.processingHint"),
                    isOn: Binding(get: { draft.hasProcessing }, set: { isOn in
                        draft.hasProcessing = isOn
                        draft = ServiceRules.fittingProcessing(draft)
                    }),
                    identifier: "serviceEditor.processingToggle"
                )
                if draft.hasProcessing { processingRows }
            }
            Text("services.timing.hint").font(Typography.footnote).foregroundStyle(Palette.ink2)
            Button(role: .destructive, action: onRemove) { Text("common.remove") }
                .buttonStyle(.belloLink)
                .accessibilityLabel(Text("services.timing.remove"))
                .accessibilityIdentifier("serviceEditor.timing.remove")
        }
        .onChange(of: draft.minutes) { draft = ServiceRules.fittingProcessing(draft) }
    }

    // MARK: - Parts

    @ViewBuilder
    private var processingRows: some View {
        menuRow("services.timing.processingLength", selection: $draft.processingMinutes,
                options: ServiceRules.processingOptions(visitMinutes: draft.minutes,
                                                        including: draft.processingMinutes),
                identifier: "serviceEditor.processingMenu")
        menuRow("services.timing.processingStart", selection: $draft.processingStartMinutes,
                options: ServiceRules.processingStartOptions(
                    visitMinutes: draft.minutes, processing: draft.processingMinutes,
                    including: draft.processingStartMinutes
                ),
                identifier: "serviceEditor.processingStartMenu", zero: "services.timing.processingStartNow")
    }

    private func menuRow(
        _ title: LocalizedStringResource, selection: Binding<Int>, options: [Int], identifier: String,
        zero: LocalizedStringResource = "services.timing.none"
    ) -> some View {
        // The shared menu row with its own title, as Consent and Recommended follow-up in the same editor (E10): the
        // title and its value share the line whenever both fit, so "Clean-up after · None" reads like "Prep before ·
        // None" (FD-76); the form's 96 pt label column stacked any title longer than it.
        MenuRow(title: title, selection: selection, value: label(selection.wrappedValue, zero: zero)) {
            ForEach(options, id: \.self) { minutes in
                Text(verbatim: label(minutes, zero: zero)).tag(minutes)
            }
        }
        .padding(.horizontal, Spacing.md)
        .accessibilityIdentifier(identifier)
    }

    /// "None", "Now" or "15 min".
    private func label(_ minutes: Int, zero: LocalizedStringResource) -> String {
        minutes == 0 ? text(zero) : formatters.minutes(minutes)
    }

    private func text(_ key: LocalizedStringResource) -> String {
        String(localized: key.localized(in: locale))
    }
}
