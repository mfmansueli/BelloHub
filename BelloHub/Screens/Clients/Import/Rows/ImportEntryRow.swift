//
//  ImportEntryRow.swift
//  BelloHub
//

import SwiftUI

/// One client she can bring over: an avatar, the name, the phone, and a round check she taps. The whole row is the
/// button and one VoiceOver element ("Ana Costa, +55 11 98765-4321, selected").
///
/// The check is drawn here and not with the list's edit-mode selection because the system draws a white check on the
/// tint, which on `ink` in dark appearance is cream-on-white (1.1:1); this one uses the token pair for both.
struct ImportEntryRow: View {
    let entry: ImportEntry
    let phoneText: String?
    let isSelected: Bool
    /// Her list already has this person (same phone): importing skips the row, so it says so.
    var isAlreadyInList = false
    let action: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        Button(action: action) {
            PersonRow(
                name: BidiIsolate.wrap(entry.displayName), person: .unknown(id: entry.id),
                accessories: [.mark(isOn: isSelected)]
            ) {
                secondaryLine
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("importClients.row.\(entry.id)")
    }

    @ViewBuilder
    private var secondaryLine: some View {
        if isAlreadyInList { Text("import.row.alreadyInList") }
        if let phoneText {
            Text(spoken: phoneText, locale: locale)
        } else {
            Text("import.noPhone")
        }
    }
}
