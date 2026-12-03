//
//  SheetConfirmButton.swift
//  BelloHub
//

import SwiftUI

/// A sheet's Save in its toolbar, which says it is saving instead of closing (boards 14I-14J): the sheet stays, with
/// what she typed, until the write is confirmed. The one prominent control of the sheet, in the primary button's
/// orange, as the approved drawings have it (8E, 10I, 14E).
struct SheetConfirmButton: View {
    let title: Text
    let busyTitle: Text
    var isBusy = false
    var isEnabled = true
    let identifier: String
    let action: () -> Void

    var body: some View {
        Button(role: .confirm, action: action) {
            (isBusy ? busyTitle : title).foregroundStyle(isBusy || !isEnabled ? Palette.ink2 : Palette.onAction)
        }
            .buttonStyle(.glassProminent)
            .tint(Palette.action)
            .disabled(isBusy || !isEnabled)
            .keyboardShortcut(.defaultAction)
            .accessibilityIdentifier(identifier)
    }
}
