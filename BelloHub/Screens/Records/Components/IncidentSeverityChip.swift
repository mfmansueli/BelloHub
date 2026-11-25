//
//  IncidentSeverityChip.swift
//  BelloHub
//

import SwiftUI

/// How serious she noted a reaction, as a chip with the word (never color alone). Shared by the history row and the
/// opened note.
struct IncidentSeverityChip: View {
    let severity: IncidentSeverity

    var body: some View {
        HStack(spacing: Spacing.xs + Spacing.xxs) {
            Circle().fill(style.dot).frame(width: 6, height: 6).accessibilityHidden(true)
            Text(severity.title).font(Typography.caption).foregroundStyle(style.foreground)
        }
        .padding(.horizontal, Spacing.row)
        .frame(minHeight: 26)
        .background(style.background, in: Capsule())
    }

    private var style: StatusStyle {
        switch severity {
        case .mild: StatusPalette.completed
        case .moderate: StatusPalette.pending
        case .severe: StatusPalette.attention
        }
    }
}
