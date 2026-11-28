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
            // The shared menu row (ROW-1): title and plan share the line only while both fit whole.
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                MenuRow(
                    title: "visitForm.plan.title", selection: selection, value: chosenTitle,
                    titleFont: Typography.metaStrong, titleColor: Palette.ink2, minHeight: Spacing.touchTarget
                ) {
                    Text("visitForm.plan.none").tag(UUID?.none)
                    ForEach(viewModel.planChoices) { choice in
                        Text(verbatim: choice.plan.title).tag(UUID?.some(choice.id))
                    }
                }
                .disabled(viewModel.isLocked)
                .accessibilityIdentifier("visitForm.planPicker")
                if let choice = viewModel.chosenPlan {
                    Text(session(choice)).font(Typography.meta).foregroundStyle(Palette.sageText)
                        .accessibilityIdentifier("visitForm.plan.session")
                }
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

    private var chosenTitle: String {
        viewModel.chosenPlan?.plan.title ?? LocalizedStringResource("visitForm.plan.none").resolved(in: locale)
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
