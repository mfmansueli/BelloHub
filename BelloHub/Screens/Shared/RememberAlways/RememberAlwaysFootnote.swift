//
//  RememberAlwaysFootnote.swift
//  BelloHub
//

import SwiftUI

/// "Shows before every visit of Marina. Only you see it."
struct RememberAlwaysFootnote: View {
    let firstName: String
    @Environment(\.locale) private var locale

    var body: some View {
        Label {
            Text(spoken: LocalizedStringResource(
                "rememberAlways.footnote", defaultValue: "Shows before every visit with \(firstName). Only you see it."
            ), locale: locale)
            .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(icon: .lock)
        }
        .font(Typography.footnote)
        .foregroundStyle(Palette.ink2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
