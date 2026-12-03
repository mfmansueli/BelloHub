//
//  VisitChangeHistoryCard.swift
//  BelloHub
//

import SwiftUI

/// The record's own story (created, finalized, locked, every correction), folded away: it is about the record, not
/// about the client.
struct VisitChangeHistoryCard: View {
    let trail: [RecordTrailEntry]
    let formatters: Formatters
    let professionalName: String
    @State private var isExpanded = false

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(trail.enumerated()), id: \.element.id) { index, entry in
                    RecordTrailRow(entry: entry, formatters: formatters, professionalName: professionalName,
                                   isLast: index == trail.count - 1)
                }
            }
            .padding(.top, Spacing.md)
        } label: {
            Label { Text("visitDetail.history") } icon: { Image(icon: .history) }
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
        }
        .tint(Palette.ink2)
        .padding(Spacing.md)
        .belloCard()
        // A container, so the identifier names the card and leaves each trail row its own ("recordHistory.trail.…").
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("visitDetail.history")
    }
}
