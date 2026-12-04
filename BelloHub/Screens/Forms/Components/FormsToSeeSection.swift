//
//  FormsToSeeSection.swift
//  BelloHub
//

import SwiftUI

/// "To see" (D163, F2): the faces of who answered and waits for her, side by side, with "See all" to Clients on To see.
struct FormsToSeeSection: View {
    let rows: [FormAnswerRow]
    let formatters: Formatters
    /// Nil hides "See all" where Clients cannot be opened.
    let onSeeAll: (() -> Void)?
    let open: (FormAnswerRow) -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader(
                title: Text("formAnswers.toSee"),
                trailing: onSeeAll.map {
                    .action(Text("forms.toSee.seeAll"), identifier: "forms.toSee.seeAll", perform: $0)
                } ?? .none,
                placement: .inline
            )
            if dynamicTypeSize.isAccessibilitySize {
                // Side by side a name at the largest sizes has no room: one under the other.
                VStack(alignment: .leading, spacing: Spacing.row) { faces }
            } else {
                ScrollView(.horizontal) {
                    HStack(alignment: .top, spacing: Spacing.sm) { faces }
                        .padding(.horizontal, Spacing.gutter)
                }
                .scrollIndicators(.hidden)
                // The faces run to both edges of the screen, past the page's margins.
                .padding(.horizontal, -Spacing.gutter)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("forms.toSee")
    }

    private var faces: some View {
        ForEach(rows) { row in
            Button { open(row) } label: {
                FormWaitingFace(row: row, formatters: formatters, now: Date())
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("forms.toSee.\(row.id.uuidString)")
        }
    }
}
