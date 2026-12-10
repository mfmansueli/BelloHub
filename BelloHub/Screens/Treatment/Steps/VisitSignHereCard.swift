//
//  VisitSignHereCard.swift
//  BelloHub
//

import SwiftUI

/// "Before you start" in Register visit (F13; P4 D243, P8 D246, D247): the shared `BeforeVisitCareCard` for this
/// visit's client and service, under its title. The service's own consent comes first, then her consents the client
/// has not signed, or signed in a version that asks again, and the health form when it is missing or due for an
/// update. Signed here, the row goes. A suggestion only: it never stops the visit. Without Pro, Sign here opens the
/// plan (D242).
struct VisitSignHereCard: View {
    let viewModel: TreatmentFlowViewModel
    @Environment(FormsService.self) private var forms: FormsService?

    var body: some View {
        card.task { if let forms, !forms.hasLoaded { try? await forms.load() } }
    }

    @ViewBuilder
    private var card: some View {
        let care = viewModel.care
        if let client = viewModel.client, !viewModel.isLocked, care.health.needsAction || !care.actionable.isEmpty {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                SectionHeader(title: "beforeVisit.care.title")
                BeforeVisitCareCard(
                    care: care, client: client, formatters: viewModel.formatters, identifierPrefix: "visitForm",
                    onSigned: { Task { await viewModel.reloadConsents() } }
                )
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("visitForm.signHere")
        }
    }
}
