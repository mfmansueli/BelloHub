//
//  WhatToRecordSheet.swift
//  BelloHub
//

import SwiftUI

/// What to record opened from where she is (O9 in a visit, O10 on the client record), at the tab of that moment, with
/// the system close in its corner. The screen that opened it follows at once: it reads the same template.
struct WhatToRecordSheet: View {
    let profile: ProfileService
    let tab: RecordTemplateTab
    let closeIdentifier: String

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            RecordTemplateView(profile: profile, tab: tab)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .close) { dismiss() }
                            .accessibilityIdentifier(closeIdentifier)
                    }
                }
        }
    }
}
