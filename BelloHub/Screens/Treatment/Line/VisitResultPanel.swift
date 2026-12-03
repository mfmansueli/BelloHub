//
//  VisitResultPanel.swift
//  BelloHub
//

import SwiftUI

/// "How it went" on the visit's line: the four results as a list with a check, and after Reaction, what happened, how
/// strong it was and whether to follow up (D163, R8). With a severity the visit's reaction becomes a note of its own
/// when the visit is saved (`VisitReactionIncident`).
struct VisitResultPanel: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    let reaction: TreatmentFormField?
    let onWrite: (TreatmentFormField) -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            TreatmentResultPicker(result: Binding(get: { viewModel.draft.result }, set: { viewModel.setResult($0) }))
            if let reaction { details(reaction) }
        }
    }

    private func details(_ field: TreatmentFormField) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            FieldHeader(title: Text("visitForm.reaction.what")) { EmptyView() }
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
            if viewModel.draft.result == .reaction {
                FieldHeader(title: Text("incident.severity")) { EmptyView() }
                OptionCheckList(
                    title: Text("incident.severity"),
                    options: IncidentSeverity.allCases.map(\.rawValue),
                    isSelected: { viewModel.extras.severity?.rawValue == $0 },
                    label: { IncidentSeverity(rawValue: $0)?.title.resolved(in: locale) ?? $0 },
                    identifier: { "visitForm.reaction.severity.\($0)" },
                    onTap: { raw in
                        let tapped = OptionChipsRules.tappedSingle(raw, current: viewModel.extras.severity?.rawValue)
                        viewModel.extras.severity = tapped.flatMap(IncidentSeverity.init(rawValue:))
                    },
                    showsTitle: false, isCard: false
                )
                if viewModel.extras.severity != nil {
                    ToggleRow(
                        title: LocalizedStringResource("incident.followUp").resolved(in: locale),
                        subtitle: LocalizedStringResource(
                            viewModel.remind == nil ? "incident.followUp.detailNoAlerts" : "incident.followUp.detail"
                        ).resolved(in: locale),
                        isOn: $viewModel.extras.followsUp, identifier: "visitForm.reaction.followUp"
                    )
                }
            }
        }
    }
}
