//
//  BlockTimeVisitsSection.swift
//  BelloHub
//

import SwiftUI

/// The visits already booked in the time she is closing, and what happens to them: kept (the default) or cancelled by
/// her, which never counts against a client (WORK-14).
struct BlockTimeVisitsSection: View {
    let viewModel: BlockTimeViewModel
    let formatters: Formatters
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: "blockTime.section.visits")
            ListCard(dividerInset: PersonRowMetrics.dividerInset) {
                ForEach(Array(viewModel.affectedVisits.enumerated()), id: \.element.id) { index, visit in
                    visitRow(visit, index: index)
                }
            }
            .environment(\.isOnMist, false)
            VStack(spacing: Spacing.sm) {
                ChoiceCard(
                    title: String(localized: LocalizedStringResource(
                        "blockTime.choice.keep.title", defaultValue: "Keep them for now", locale: locale
                    )),
                    subtitle: String(localized: LocalizedStringResource(
                        "blockTime.choice.keep.subtitle",
                        defaultValue: "The appointments stay booked. You decide later.", locale: locale
                    )),
                    isSelected: viewModel.visitChoice == .keep, identifier: "blockTime.choice.keep"
                ) { viewModel.visitChoice = .keep }
                ChoiceCard(
                    title: String(localized: LocalizedStringResource(
                        "blockTime.choice.cancel.title", defaultValue: "Cancel and invite to rebook", locale: locale
                    )),
                    subtitle: String(localized: LocalizedStringResource(
                        "blockTime.choice.cancel.subtitle",
                        defaultValue: "Canceled by you, so it never counts against a client.", locale: locale
                    )),
                    isSelected: viewModel.visitChoice == .cancelAndInvite,
                    identifier: "blockTime.choice.cancelAndInvite"
                ) { viewModel.visitChoice = .cancelAndInvite }
            }
            .padding(.top, Spacing.row)
        }
    }

    private func visitRow(_ visit: Appointment, index: Int) -> some View {
        PersonRow(name: viewModel.clientName(for: visit), person: .client(visit.clientID)) {
            Text(spoken: "\(visit.serviceName) · \(formatters.dateTime(visit.startsAt))", locale: locale)
        }
        .padding(.horizontal, Spacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("blockTime.visit.\(index)")
    }
}
