//
//  IconAboveLabelStyle.swift
//  BelloHub
//

import SwiftUI

/// A label with its icon above its words (`isAbove`) or beside them. `BelloButtonStyle` puts the icon above at the
/// accessibility text sizes, so the words have the button's whole width: beside the icon German "Als abgeschlossen
/// markieren" broke inside "abgeschlossen" (SNAP-1's snapshots).
struct IconAboveLabelStyle: LabelStyle {
    let isAbove: Bool

    func makeBody(configuration: Configuration) -> some View {
        let layout = isAbove
            ? AnyLayout(VStackLayout(spacing: Spacing.xxs))
            : AnyLayout(HStackLayout(spacing: Spacing.sm))
        layout {
            configuration.icon
            configuration.title
        }
    }
}
