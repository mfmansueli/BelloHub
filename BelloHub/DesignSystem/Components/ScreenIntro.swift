//
//  ScreenIntro.swift
//  BelloHub
//

import SwiftUI

/// The one short line under a screen's or a sheet's title, only when the title can't say it alone (COPY-1, D111,
/// DESIGN.md "Secondary text"). Every intro goes through here so it has the secondary style everywhere (footnote,
/// ink2) and stays a step quieter than the controls; screens used to set body, meta or footnote each their own way.
/// `SecondaryTextFitTests` holds each intro to one line.
struct ScreenIntro: View {
    private let text: Text

    init(_ key: LocalizedStringKey) {
        text = Text(key)
    }

    /// For an intro the screen builds itself (an argument, a choice between two keys).
    init(_ text: Text) {
        self.text = text
    }

    var body: some View {
        text
            .font(Typography.footnote)
            .foregroundStyle(Palette.ink2)
    }
}

#Preview {
    VStack(alignment: .leading, spacing: Spacing.sm) {
        Text(verbatim: "Availability").font(Typography.section).foregroundStyle(Palette.ink)
        ScreenIntro(Text(verbatim: "Changes reach your booking page right away."))
    }
    .padding()
    .background(Palette.bg)
}
