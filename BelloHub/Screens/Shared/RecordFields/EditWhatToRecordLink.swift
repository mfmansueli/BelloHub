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

    @Environment(ProfileService.self) private var profile
    @State private var isPresented = false

    var body: some View {
        Button { isPresented = true } label: { Text("visitForm.editWhatToRecord") }
            .buttonStyle(.belloLink)
            .accessibilityIdentifier(identifier)
            .belloSheet(isPresented: $isPresented) {
                WhatToRecordSheet(profile: profile, tab: tab, closeIdentifier: "\(identifier).closeButton")
            }
    }
}
