//
//  KeepOnRecordPlaceRow.swift
//  BelloHub
//

import SwiftUI

/// "Where: Allergies" on "Keep on record" (CV-RE3): one read-only row, for a source with one place on the record.
struct KeepOnRecordPlaceRow: View {
    let title: Text

    var body: some View {
        ListCard(dividerInset: Spacing.md) {
            LabeledValueRow(label: Text("keepOnRecord.where")) { title }
        }
        .accessibilityIdentifier("keepOnRecord.where")
    }
}
