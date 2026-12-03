//
//  SheetPrimaryBar.swift
//  BelloHub
//

import SwiftUI

/// The foot of a sheet: its one primary button, full width at the bottom, over the sheet's background (D126, the
/// prototype's "✕ and title at the top, one main button at the bottom"). With `SheetHeader` it is the head and foot
/// every sheet of the client flows shares. Put it on the sheet's scroll view with `sheetPrimaryAction(...)`. While the
/// button is off because something is missing, `note` says what, in one line under it (the incident form's pattern);
/// `isDone` says what was just saved, with its check. `style` is secondary when the work of the screen is already done.
struct SheetPrimaryBar: View {
    let title: Text
    var identifier: String
    var isLoading = false
    var isEnabled = true
    var note: Note?
    var style = BelloButtonStyle.belloPrimary
    let action: () -> Void

    /// What is missing before the button works, or what it has just done.
    struct Note {
        let text: Text
        let identifier: String
        var isDone = false
    }

    var body: some View {
        VStack(spacing: Spacing.sm) {
            Button(action: action) { title }
                .buttonStyle(style)
                .buttonLoading(isLoading)
                .disabled(!isEnabled)
                .accessibilityIdentifier(identifier)
            if let note {
                HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
                    if note.isDone { Image(icon: .check).accessibilityHidden(true) }
                    note.text
                }
                .font(Typography.footnote)
                .foregroundStyle(note.isDone ? Palette.sageText : Palette.ink2)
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
        note: SheetPrimaryBar.Note? = nil, style: BelloButtonStyle = .belloPrimary, action: @escaping () -> Void
    ) -> some View {
        safeAreaInset(edge: .bottom) {
            SheetPrimaryBar(
                title: title, identifier: identifier, isLoading: isLoading, isEnabled: isEnabled, note: note,
                style: style, action: action
            )
        }
    }
}
