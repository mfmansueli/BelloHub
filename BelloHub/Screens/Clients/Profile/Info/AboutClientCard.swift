//
//  AboutClientCard.swift
//  BelloHub
//

import SwiftUI

/// About a client (D161 A1): only what she has noted. Tapping a row corrects it. Allergies are red, lists are chips,
/// a field she switched off says so, and one Add offers everything still empty. The field she just made stays in sight,
/// marked, so she can fill it in.
struct AboutClientCard: View {
    let rows: [AboutClientRow]
    /// The field she just made or filled in, marked on screen.
    var highlightedField: String?
    let actions: AboutClientActions

    var body: some View {
        let shown = AboutClientRow.shown(rows, highlighted: highlightedField)
        VStack(alignment: .leading, spacing: Spacing.sm) {
            if shown.isEmpty { empty } else { filled(shown) }
            // O10 (D337, track B): what every record asks, changed from here.
            EditWhatToRecordLink(tab: .client, identifier: "clientRecord.editWhatToRecord")
                .padding(.horizontal, Spacing.xs)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientProfile.knowledge")
    }

    private func filled(_ shown: [AboutClientRow]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader(
                title: Text("clientRecord.about.goodToRemember"),
                trailing: .add(identifier: "clientRecord.about.add", perform: actions.add), placement: .inline,
                identifier: "clientProfile.knowledge.header"
            )
            ListCard(dividerInset: Spacing.md) {
                ForEach(shown) { row in
                    AboutClientRowView(row: row, isHighlighted: row.isHighlighted(highlightedField)) {
                        actions.perform(row.target)
                    }
                }
            }
            FooterNote(text: "clientRecord.about.shownNote")
                .padding(.horizontal, Spacing.xs)
        }
    }

    private var empty: some View {
        EmptyState(
            icon: .user, title: Text("clientRecord.about.empty.title"),
            message: Text("clientRecord.about.empty.message"),
            actions: [
                .secondary(Text("common.add"), icon: .plus, id: "clientRecord.about.add", action: actions.add)
            ]
        )
        .emptyRecordPart()
    }
}
