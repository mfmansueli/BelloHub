//
//  EditWhatToRecordLink.swift
//  BelloHub
//

import SwiftUI

/// "Edit what to record", a quiet link (O10, D337): opens What to record at `tab` in a sheet, so she changes what
/// every client's record asks without leaving the record she is reading.
struct EditWhatToRecordLink: View {
    let tab: RecordTemplateTab
    let identifier: String

    @State private var isPresented = false

    var body: some View {
        Button { isPresented = true } label: { Text("visitForm.editWhatToRecord") }
            .buttonStyle(.belloLink)
            .accessibilityIdentifier(identifier)
            .belloSheet(isPresented: $isPresented) {
                Sheet(tab: tab, closeIdentifier: "\(identifier).closeButton")
            }
    }

    /// Reads the profile only once the sheet opens, so a card that shows the link (About, in snapshots and previews)
    /// needs no ProfileService of its own.
    private struct Sheet: View {
        let tab: RecordTemplateTab
        let closeIdentifier: String

        @Environment(ProfileService.self) private var profile

        var body: some View {
            WhatToRecordSheet(profile: profile, tab: tab, closeIdentifier: closeIdentifier)
        }
    }
}
