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
            VStack(spacing: 0) {
                ForEach(Array(viewModel.affectedVisits.enumerated()), id: \.element.id) { index, visit in
                    if index > 0 { Divider().overlay(Palette.hairline) }
                    visitRow(visit, index: index)
                }
            }
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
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
        HStack(spacing: Spacing.row) {
            Avatar(name: viewModel.clientName(for: visit), id: visit.clientID.uuidString, size: 40)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: viewModel.clientName(for: visit))
                    .font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                Text(spoken: "\(visit.serviceName) · \(formatters.dateTime(visit.startsAt))", locale: locale)
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
            }
            Spacer(minLength: 0)
        }
        .padding(Spacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("blockTime.visit.\(index)")
    }
}
