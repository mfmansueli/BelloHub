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
            // A checked list in place (D274), not option cards.
            InlineChoiceList(
                options: Self.options, isSelected: { viewModel.visitChoice == $0.choice },
                title: { Text($0.title) }, subtitle: { Text($0.subtitle) },
                identifier: { "blockTime.choice.\($0.id)" }, onSelect: { viewModel.visitChoice = $0.choice }
            )
            .environment(\.isOnMist, false)
            .padding(.top, Spacing.row)
        }
    }

    /// One way to treat the visits inside the block.
    private struct Option: Identifiable {
        let choice: BlockPlanner.VisitChoice
        let id: String
        let title: LocalizedStringResource
        let subtitle: LocalizedStringResource
    }

    private static let options = [
        Option(
            choice: .keep, id: "keep",
            title: LocalizedStringResource("blockTime.choice.keep.title", defaultValue: "Keep them for now"),
            subtitle: LocalizedStringResource(
                "blockTime.choice.keep.subtitle", defaultValue: "The appointments stay booked. You decide later."
            )
        ),
        Option(
            choice: .cancelAndInvite, id: "cancelAndInvite",
            title: LocalizedStringResource(
                "blockTime.choice.cancel.title", defaultValue: "Cancel and invite to rebook"
            ),
            subtitle: LocalizedStringResource(
                "blockTime.choice.cancel.subtitle",
                defaultValue: "Canceled by you, so it never counts against a client."
            )
        )
    ]

    private func visitRow(_ visit: Appointment, index: Int) -> some View {
        PersonRow(name: viewModel.clientName(for: visit), person: .client(visit.clientID)) {
            Text(spoken: "\(visit.serviceName) · \(formatters.dateTime(visit.startsAt))", locale: locale)
        }
        .padding(.horizontal, Spacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("blockTime.visit.\(index)")
    }
}
