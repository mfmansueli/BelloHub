//
//  FormSendVisitRow.swift
//  BelloHub
//

import SwiftUI

/// "For the appointment" on the send sheet (D188, H2.2; canvas documentos-adicionar item 2): the client's next visit
/// is chosen, so the page names it and her photos land in it; the system menu offers her other visits and none.
struct FormSendVisitRow: View {
    @Bindable var viewModel: FormSendViewModel

    @Environment(\.locale) private var locale

    var body: some View {
        ListCard {
            MenuRow(title: "formSend.visit", selection: $viewModel.visitID, value: value, minHeight: 52) {
                ForEach(viewModel.visits) { visit in
                    Text(verbatim: label(of: visit)).tag(Optional(visit.id))
                }
                Text("formSend.visit.none").tag(UUID?.none)
            }
            .padding(.horizontal, Spacing.md)
        }
        .environment(\.isOnMist, false)
        .disabled(viewModel.isWorking)
        .accessibilityIdentifier("formSend.visit")
    }

    private var value: String {
        guard let visit = viewModel.visits.first(where: { $0.id == viewModel.visitID }) else {
            return LocalizedStringResource("formSend.visit.none").resolved(in: locale)
        }
        return label(of: visit)
    }

    /// "Thu 10 Dec, 14:00 · Microneedling": only she sees it; the page gets the time alone.
    private func label(of visit: Appointment) -> String {
        let when = visit.startsAt.formatted(
            .dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute().locale(locale)
        )
        return visit.serviceName.isEmpty ? when : when + " · " + visit.serviceName
    }
}
