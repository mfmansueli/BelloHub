//
//  IncidentLineSection.swift
//  BelloHub
//

import SwiftUI

/// One part of a reaction note on its line (D163, V2): its dot, its name and what she chooses or wrote.
struct IncidentLineSection<Content: View>: View {
    /// Nil where the content already says its own name (a note, a row, a switch).
    var title: LocalizedStringKey?
    let dot: TimelineDot
    var isLast = false
    @ViewBuilder let content: Content

    var body: some View {
        TimelineRow(dot: dot, isLast: isLast) {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                if let title {
                    Text(title)
                        .font(Typography.metaStrong)
                        .foregroundStyle(Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                }
                content
            }
        }
    }
}
