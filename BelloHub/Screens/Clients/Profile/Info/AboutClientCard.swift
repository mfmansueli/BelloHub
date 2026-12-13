//
//  AboutClientCard.swift
//  BelloHub
//

import SwiftUI

/// About a client (D161 A1, CV-SO1): only what she has noted, in two groups: "Important to know" (allergies in red,
/// sensitivities, the note, the fields she marked for it) above "What to remember" (preferences, requests, her other
/// fields). Each row opens what it says; one Add on the first title offers everything still empty; a field she switched
/// off says so. The field she just made stays in sight, marked, so she can fill it in. "Adjust this record" ends it
/// (MR-O10).
struct AboutClientCard: View {
    let rows: [AboutClientRow]
    /// The field she just made or filled in, marked on screen.
    var highlightedField: String?
    let actions: AboutClientActions

    var body: some View {
        let shown = AboutClientRow.shown(rows, highlighted: highlightedField)
        let groups = AboutClientRow.grouped(shown)
        VStack(alignment: .leading, spacing: Spacing.section) {
            if shown.isEmpty {
                empty
            } else {
                if !groups.important.isEmpty {
                    group(
                        "clientProfile.important.title", rows: groups.important, hasAdd: true,
                        identifier: "clientProfile.knowledge.header"
                    )
                }
                if !groups.remember.isEmpty {
                    group(
                        "clientRecord.about.remember", rows: groups.remember, hasAdd: groups.important.isEmpty,
                        identifier: groups.important.isEmpty
                            ? "clientProfile.knowledge.header" : "clientProfile.knowledge.remember.header"
                    )
                }
            }
            // O10 (D337, track B): what every record asks, changed from here.
            EditWhatToRecordLink(tab: .client, identifier: "clientRecord.editWhatToRecord")
                .padding(.horizontal, Spacing.xs)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientProfile.knowledge")
    }

    private func group(
        _ title: LocalizedStringKey, rows: [AboutClientRow], hasAdd: Bool, identifier: String
    ) -> some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader(
                title: Text(title),
                trailing: hasAdd ? .add(identifier: "clientRecord.about.add", perform: actions.add) : .none,
                placement: .inline, identifier: identifier
            )
            ListCard(dividerInset: Spacing.md) {
                ForEach(rows) { row in
                    AboutClientRowView(row: row, isHighlighted: row.isHighlighted(highlightedField)) {
                        actions.perform(row.target)
                    }
                }
            }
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
