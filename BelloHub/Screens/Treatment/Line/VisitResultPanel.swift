//
//  VisitResultPanel.swift
//  BelloHub
//

import SwiftUI

/// "How it went" on the visit's line: the four results as a list with a check, and after Reaction three short rows
/// that each open their own list (D163, R8; board 15): what happened, how strong it was and, once there is a severity,
/// whether to follow up tomorrow. One row is open at a time, so the field stays short. With a severity the visit's
/// reaction becomes a note of its own when the visit is saved (`VisitReactionIncident`).
struct VisitResultPanel: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    let reaction: TreatmentFormField?
    let onWrite: (TreatmentFormField) -> Void

    @Environment(\.locale) private var locale
    @Environment(\.motionPolicy) private var policy
    @State private var openRow: VisitReactionDetails.Row?

    private static let followUpTomorrow = "tomorrow"
    private static let followUpNone = "none"

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            TreatmentResultPicker(result: Binding(get: { viewModel.draft.result }, set: { viewModel.setResult($0) }))
            if let reaction { details(reaction) }
        }
    }

    // MARK: - Rows

    private func details(_ field: TreatmentFormField) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            what(field)
            if viewModel.draft.result == .reaction {
                divider
                severity
                if viewModel.extras.severity != nil {
                    divider
                    followUp
                }
            }
        }
        .onAppear {
            guard openRow == nil else { return }
            openRow = VisitReactionDetails.firstEmpty(
                what: viewModel.draft.value(for: field.key), hasSeverity: viewModel.extras.severity != nil
            )
        }
    }

    private func what(_ field: TreatmentFormField) -> some View {
        let lines = TreatmentAnswerFormat.textLines(viewModel.draft.value(for: field.key))
        return ValueDisclosure(
            title: Text("visitForm.reaction.what"), value: lines.isEmpty ? nil : viewModel.formatters.list(lines),
            isExpanded: isOpen(.what), identifier: "visitForm.reaction.whatRow"
        ) {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                TreatmentFieldInput(
                    field: field,
                    value: Binding(
                        get: { viewModel.draft.value(for: field.key) }, set: { viewModel.set($0, for: field.key) }
                    ),
                    textSuggestions: viewModel.quickTags(for: field),
                    onAddOption: { viewModel.addTag($0, save: $1, field: field) },
                    onRemoveOption: { viewModel.removeTag($0, field: field) },
                    editing: TreatmentOptionEditing(form: viewModel, field: field), showsTitle: false,
                    onWrite: { onWrite(field) }
                )
                SaveToSuggestionsLink(viewModel: viewModel, field: field)
            }
        }
    }

    private var severity: some View {
        ValueDisclosure(
            title: Text("incident.severity"), value: viewModel.extras.severity?.title.resolved(in: locale),
            isExpanded: isOpen(.severity), identifier: "visitForm.reaction.severityRow"
        ) {
            OptionCheckList(
                title: Text("incident.severity"),
                options: IncidentSeverity.allCases.map(\.rawValue),
                isSelected: { viewModel.extras.severity?.rawValue == $0 },
                label: { IncidentSeverity(rawValue: $0)?.title.resolved(in: locale) ?? $0 },
                identifier: { "visitForm.reaction.severity.\($0)" },
                onTap: { raw in
                    let tapped = OptionChipsRules.tappedSingle(raw, current: viewModel.extras.severity?.rawValue)
                    viewModel.extras.severity = tapped.flatMap(IncidentSeverity.init(rawValue:))
                    // One answer closes its own list; the next row is right under it.
                    if tapped != nil { show(nil) }
                },
                showsTitle: false, isCard: false
            )
        }
    }

    /// "Follow up: Tomorrow" or "Don't follow up". The reminder rings tomorrow morning, as Report a reaction's does;
    /// with alerts off the note is only marked on the record, which the line under the list says.
    private var followUp: some View {
        ValueDisclosure(
            title: Text("visitForm.reaction.followUpIn"), value: followUpTitle(followUpChoice),
            isExpanded: isOpen(.followUp), identifier: "visitForm.reaction.followUpRow"
        ) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                OptionCheckList(
                    title: Text("visitForm.reaction.followUpIn"),
                    options: [Self.followUpTomorrow, Self.followUpNone],
                    isSelected: { $0 == followUpChoice }, label: followUpTitle,
                    identifier: { "visitForm.reaction.followUp.\($0)" },
                    onTap: { choice in
                        viewModel.extras.followsUp = choice == Self.followUpTomorrow
                        show(nil)
                    },
                    showsTitle: false, isCard: false
                )
                Text(viewModel.remind == nil ? "incident.followUp.detailNoAlerts" : "incident.followUp.detail")
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var divider: some View {
        Rectangle().fill(Palette.hairline).frame(height: 1).accessibilityHidden(true)
    }

    // MARK: - Helpers

    private var followUpChoice: String {
        viewModel.extras.followsUp ? Self.followUpTomorrow : Self.followUpNone
    }

    private func followUpTitle(_ choice: String) -> String {
        let key: LocalizedStringResource = choice == Self.followUpTomorrow
            ? "visitForm.reaction.followUp.tomorrow" : "visitForm.reaction.followUp.none"
        return key.resolved(in: locale)
    }

    /// Opening one row closes the one that was open.
    private func isOpen(_ row: VisitReactionDetails.Row) -> Binding<Bool> {
        Binding(get: { openRow == row }, set: { show($0 ? row : nil) })
    }

    private func show(_ row: VisitReactionDetails.Row?) {
        withAnimation(MotionChange.animation(.rows, policy: policy)) { openRow = row }
    }
}
