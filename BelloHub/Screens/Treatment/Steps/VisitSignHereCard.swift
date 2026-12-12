//
//  VisitSignHereCard.swift
//  BelloHub
//

import SwiftUI

/// "Before you start" in Register visit (F13, CV-NT4; P4 D243, P8 D246, D247, D333a): the one `BeforeVisitCareCard`
/// the appointment shows, for this visit's client and service. On top what to read about her (Important to know, the
/// note for this visit, the last time), then the service's own consent, her consents not signed or signed in a version
/// that asks again, and the health form when it is missing or due. Signed here, the row goes. A suggestion only: it
/// never stops the visit. Without Pro, Sign here opens the plan (D242). The card decides alone when it has nothing to
/// say; a locked record shows none of it.
struct VisitSignHereCard: View {
    let viewModel: TreatmentFlowViewModel
    /// "See all" on Important to know: her record's About, the same door as the bar's name.
    var onOpenAbout: () -> Void = {}
    @Environment(FormsService.self) private var forms: FormsService?

    var body: some View {
        card.task { if let forms, !forms.hasLoaded { try? await forms.load() } }
    }

    @ViewBuilder
    private var card: some View {
        if let client = viewModel.client, let summary = viewModel.summary, !viewModel.isLocked {
            BeforeVisitCareCard(
                care: viewModel.care, client: client, formatters: viewModel.formatters, identifierPrefix: "visitForm",
                onSigned: { Task { await viewModel.reloadConsents() } },
                about: BeforeVisitAbout(
                    summary: summary, note: viewModel.appointment?.privateNote,
                    noteByClient: viewModel.appointment?.isNoteByClient ?? false, now: viewModel.now(),
                    onOpenAbout: onOpenAbout
                ),
                title: "beforeVisit.care.title", extra: { EmptyView() }
            )
            // Its own container around the card's, so both identifiers stay.
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("visitForm.signHere")
        }
    }
}
