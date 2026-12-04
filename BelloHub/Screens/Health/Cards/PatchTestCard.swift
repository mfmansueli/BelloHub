//
//  PatchTestCard.swift
//  BelloHub
//

import SwiftUI

/// The patch test log of one client: the tests, newest first (each opens to be changed). Add is in the header, as in
/// every list (D167); an empty log is only its words (D170).
struct PatchTestCard: View {
    let patchTests: [PatchTest]
    let formatters: Formatters
    let onRecord: () -> Void
    let onOpen: (PatchTest) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(
                "health.section.patchTests",
                trailing: .add(
                    identifier: "health.recordPatchTestButton", hint: Text("health.patch.record"), perform: onRecord
                )
            )
            if patchTests.isEmpty {
                Text("health.patch.empty")
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityIdentifier("health.patch.empty")
            } else {
                list
            }
        }
    }

    private var list: some View {
        ListCard(dividerInset: Spacing.md + IconTile.side + Spacing.row) {
            ForEach(patchTests) { patchTest in
                PatchTestRow(
                    patchTest: patchTest, formatters: formatters,
                    identifier: "health.patchTest.\(patchTest.id.uuidString)", action: { onOpen(patchTest) }
                )
            }
        }
        .environment(\.isOnMist, false)
    }
}
