//
//  KeyPointsCard.swift
//  BelloHub
//

import SwiftUI

/// A short list of facts in one card, each after its colored mark (K11, K22, FD-42): the checks of what stays hers in
/// sage, what stays sealed in amber. Read as one line each by VoiceOver; the marks are decoration.
struct KeyPointsCard: View {
    struct Point {
        let text: LocalizedStringKey
        let icon: Icon
        let color: Color
    }

    let points: [Point]

    var body: some View {
        ListCard(dividerInset: Spacing.md + Spacing.lg + Spacing.row) {
            // The points never move: their place in the list is who they are.
            ForEach(Array(points.enumerated()), id: \.offset) { _, point in
                HStack(alignment: .firstTextBaseline, spacing: Spacing.row) {
                    Image(icon: point.icon).font(Typography.callout).foregroundStyle(point.color)
                        .frame(width: Spacing.lg)
                        .accessibilityHidden(true)
                    Text(point.text).font(Typography.callout).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.row)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
        }
    }
}

extension KeyPointsCard.Point {
    /// Something that stays hers.
    static func check(_ text: LocalizedStringKey) -> Self {
        Self(text: text, icon: .check, color: Palette.sageText)
    }

    /// Something that stays sealed, never deleted.
    static func sealed(_ text: LocalizedStringKey, icon: Icon) -> Self {
        Self(text: text, icon: icon, color: Palette.amberText)
    }
}
