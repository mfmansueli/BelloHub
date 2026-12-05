//
//  AlertListCard.swift
//  BelloHub
//

import SwiftUI

/// The alerts of one section as rows of one card (D166). A long list shows its first `limit` rows and "See all", which
/// opens the rest in place; what waits for her answer has no limit, and with VoiceOver no list has one: the rotor
/// (`AlertsRotorEntries`) goes from row to row.
struct AlertListCard<Item: Identifiable, Row: View>: View {
    let items: [Item]
    var limit: Int?
    /// Of "See all", for the UI tests.
    var seeAllIdentifier = ""
    @ViewBuilder let row: (Item) -> Row

    @State private var showsAll = false
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver

    private var isCapped: Bool {
        guard let limit, !showsAll, !voiceOver else { return false }
        return items.count > limit
    }

    var body: some View {
        ListCard(dividerInset: Spacing.md + IconTile.side + Spacing.row) {
            ForEach(isCapped ? Array(items.prefix(limit ?? items.count)) : items) { item in
                row(item).motionRow()
            }
            if isCapped {
                Button { showsAll = true } label: {
                    Text("home.seeAll").frame(maxWidth: .infinity)
                }
                .buttonStyle(.belloLink)
                .padding(.horizontal, Spacing.md)
                .accessibilityIdentifier(seeAllIdentifier)
            }
        }
        .environment(\.isOnMist, false)
    }
}

#if DEBUG
#Preview {
    AlertListCard(items: AppointmentStatus.allCases.map(PreviewItem.init), limit: 3) { item in
        Text(verbatim: "\(item.status)").padding()
    }
    .padding()
    .background(MistBackdrop())
}

private struct PreviewItem: Identifiable {
    let status: AppointmentStatus
    var id: String { status.rawValue }
}
#endif
