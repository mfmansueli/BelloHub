//
//  VisitAlertLine.swift
//  BelloHub
//

import SwiftUI

/// The allergies and sensitivities in one line of red, wherever the top of the form is not on screen (D163, R9: the
/// allergy line never leaves).
struct VisitAlertLine: View {
    let text: String

    @Environment(\.locale) private var locale

    var body: some View {
        Label {
            Text(spoken: text, locale: locale)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(icon: .alert).iconFont(13, weight: .semibold)
        }
        .font(Typography.footnoteStrong)
        .foregroundStyle(Palette.coralText)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("visitForm.alert")
    }
}
