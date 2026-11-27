//
//  VisitPlanCard.swift
//  BelloHub
//

import SwiftUI

/// "Treatment plan" on the visit form (D62-9): shown only when the client has a plan. A native menu picker with "Not
/// part of a plan" first, and which session this visit is. Read only once the record is locked.
struct VisitPlanCard: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        if !viewModel.planChoices.isEmpty {
            HStack(spacing: Spacing.row) {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text("visitForm.plan.title").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                    if let choice = viewModel.chosenPlan {
                        Text(session(choice)).font(Typography.meta).foregroundStyle(Palette.sageText)
                            .accessibilityIdentifier("visitForm.plan.session")
                    }
                }
                Spacer(minLength: Spacing.sm)
                Picker(selection: selection) {
                    Text("visitForm.plan.none").tag(UUID?.none)
                    ForEach(viewModel.planChoices) { choice in
                        Text(verbatim: choice.plan.title).tag(UUID?.some(choice.id))
                    }
                } label: {
                    Text("visitForm.plan.title")
                }
                .pickerStyle(.menu)
                .labelsHidden()
                .tint(Palette.ink)
                .disabled(viewModel.isLocked)
                .frame(minHeight: Spacing.touchTarget)
                .accessibilityIdentifier("visitForm.planPicker")
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .belloCard(cornerRadius: Radius.tile)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("visitForm.plan")
        }
    }

    private var selection: Binding<UUID?> {
        Binding(get: { viewModel.sessionPlanID }, set: { viewModel.selectPlan($0) })
    }

    /// "Session 3 of 6".
    private func session(_ choice: SessionPlanChoice) -> String {
        let number = viewModel.session(in: choice)
        let total = choice.progress.totalSessions
        return LocalizedStringResource(
            "visitForm.plan.session", defaultValue: "Session \(number) of \(total)"
        ).resolved(in: locale)
    }
}
