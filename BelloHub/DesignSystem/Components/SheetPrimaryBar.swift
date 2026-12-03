//
//  SheetPrimaryBar.swift
//  BelloHub
//

import SwiftUI

/// The foot of a sheet: its one primary button, full width at the bottom, over the sheet's background (D126, the
/// prototype's "✕ and title at the top, one main button at the bottom"). With `SheetHeader` it is the head and foot
/// every sheet of the client flows shares. Put it on the sheet's scroll view with `sheetPrimaryAction(...)`. While the
/// button is off because something is missing, `note` says what, in one line under it (the incident form's pattern).
struct SheetPrimaryBar: View {
    let title: Text
    var identifier: String
    var isLoading = false
    var isEnabled = true
    var note: Note?
    let action: () -> Void

    /// What is missing before the button works.
    struct Note {
        let text: Text
        let identifier: String
    }

    var body: some View {
        VStack(spacing: Spacing.sm) {
            Button(action: action) { title }
                .buttonStyle(.belloPrimary)
                .buttonLoading(isLoading)
                .disabled(!isEnabled)
                .accessibilityIdentifier(identifier)
            if let note {
                note.text
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.center)
                    .accessibilityIdentifier(note.identifier)
            }
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .frame(maxWidth: .infinity)
        // Takes the height its words need: a two-line label at the largest sizes is never squeezed into one.
        .fixedSize(horizontal: false, vertical: true)
        .background(Palette.bg)
        .motionBar()
    }
}

extension View {
    /// The sheet's one primary action, pinned at the bottom above the keyboard and the home indicator.
    func sheetPrimaryAction(
        _ title: Text, identifier: String, isLoading: Bool = false, isEnabled: Bool = true,
        note: SheetPrimaryBar.Note? = nil, action: @escaping () -> Void
    ) -> some View {
        safeAreaInset(edge: .bottom) {
            SheetPrimaryBar(
                title: title, identifier: identifier, isLoading: isLoading, isEnabled: isEnabled, note: note,
                action: action
            )
        }
    }
}
