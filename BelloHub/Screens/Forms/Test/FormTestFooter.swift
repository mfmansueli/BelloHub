//
//  FormTestFooter.swift
//  BelloHub
//

import SwiftUI

/// The button of every step of the test, under the line that nothing is sent.
struct FormTestFooter: View {
    let title: LocalizedStringKey
    let identifier: String
    let action: () -> Void

    var body: some View {
        VStack(spacing: Spacing.sm) {
            Text("formTest.nothingSent")
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("formTest.nothingSent")
            Button(action: action) { Text(title) }
                .buttonStyle(.belloPrimary)
                .accessibilityIdentifier(identifier)
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
    }
}
