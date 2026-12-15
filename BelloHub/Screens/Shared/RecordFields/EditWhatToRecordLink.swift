//
//  EditWhatToRecordLink.swift
//  BelloHub
//

import SwiftUI

/// "Edit what to record", the one quiet door to What to record (O9, O10, D337): a pencil and the words, centered under
/// the list it ends, on About and at the end of Register visit's line (FD-50, FD-70). On its own it opens What to
/// record at `tab` in a sheet, so she changes what every client's record asks without leaving the record she is
/// reading; a screen that already presents its sheets passes `action` instead (the visit form).
struct EditWhatToRecordLink: View {
    let identifier: String
    /// 56 pt in the treatment flow, used with gloves on; 44 elsewhere.
    var minHeight = Spacing.touchTarget
    private let opening: Opening

    @State private var isPresented = false

    private enum Opening {
        case sheet(RecordTemplateTab)
        case action(() -> Void)
    }

    /// Opens What to record at `tab` in its own sheet.
    init(tab: RecordTemplateTab, identifier: String) {
        self.identifier = identifier
        opening = .sheet(tab)
    }

    /// Runs `action`: the screen opens What to record itself.
    init(identifier: String, minHeight: CGFloat = Spacing.touchTarget, action: @escaping () -> Void) {
        self.identifier = identifier
        self.minHeight = minHeight
        opening = .action(action)
    }

    var body: some View {
        switch opening {
        case .sheet(let tab):
            link { isPresented = true }
                .belloSheet(isPresented: $isPresented) {
                    Sheet(tab: tab, closeIdentifier: "\(identifier).closeButton")
                }
        case .action(let action):
            link(action)
        }
    }

    private func link(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label { Text("visitForm.editWhatToRecord") } icon: { Image(icon: .pencil) }
        }
        .buttonStyle(.belloLink)
        .frame(maxWidth: .infinity, minHeight: minHeight)
        .accessibilityIdentifier(identifier)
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
