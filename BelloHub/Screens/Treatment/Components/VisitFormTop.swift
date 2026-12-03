//
//  VisitFormTop.swift
//  BelloHub
//

import SwiftUI

/// The top of the visit form (D163, R7): the client with what to be careful about, the service and the plan as pills
/// under the name, and when the visit was.
struct VisitFormTop: View {
    let viewModel: TreatmentFlowViewModel
    /// While the service is being chosen below, its pill would ask the same thing twice.
    var hidesPills = false
    let onOpen: (VisitFormSheet) -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        if let client = viewModel.client, let summary = viewModel.summary {
            AboutClientHeader(
                name: client.name, firstName: client.firstName, ownerID: client.id, summary: summary,
                onOpen: { onOpen(.about) }, pills: { if !hidesPills { pills } }
            )
        }
    }

    @ViewBuilder
    private var pills: some View {
        FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm) {
            VisitPill(
                title: viewModel.serviceRowTitle, canChange: viewModel.canChangeServiceRow,
                identifier: "visitForm.servicePicker"
            ) { onOpen(.service) }
            if !viewModel.planChoices.isEmpty {
                VisitPill(title: planTitle, canChange: !viewModel.isLocked, identifier: "visitForm.planPicker") {
                    onOpen(.plan)
                }
            }
        }
        Text(spoken: viewModel.serviceSubtitle, locale: locale)
            .font(Typography.meta)
            .foregroundStyle(Palette.ink2)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var planTitle: String {
        [viewModel.planRowTitle, viewModel.planRowSubtitle].compactMap { $0 }.joined(separator: " · ")
    }
}
