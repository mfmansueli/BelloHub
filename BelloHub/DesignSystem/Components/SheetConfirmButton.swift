//
//  SheetConfirmButton.swift
//  BelloHub
//

import SwiftUI

/// A sheet's Save in its toolbar, which says it is saving instead of closing (boards 14I-14J): the sheet stays, with
/// what she typed, until the write is confirmed.
struct SheetConfirmButton: View {
    let title: Text
    let busyTitle: Text
    var isBusy = false
    var isEnabled = true
    let identifier: String
    let action: () -> Void

    var body: some View {
        Button(role: .confirm, action: action) { isBusy ? busyTitle : title }
            .disabled(isBusy || !isEnabled)
            .keyboardShortcut(.defaultAction)
            .accessibilityIdentifier(identifier)
    }
}
