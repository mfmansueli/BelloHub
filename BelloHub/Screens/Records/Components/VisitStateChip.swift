//
//  VisitStateChip.swift
//  BelloHub
//

import SwiftUI

/// The record's state on a line of the client's History. Only a state worth a look gets a chip there: a draft.
struct VisitStateChip: View {
    let state: VisitRecordState

    var body: some View {
        if state == .draft { StatusChip(label: "record.status.draft", style: StatusPalette.pending) }
    }
}
