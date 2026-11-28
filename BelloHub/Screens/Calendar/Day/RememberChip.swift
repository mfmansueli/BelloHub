//
//  RememberChip.swift
//  BelloHub
//

import SwiftUI

/// "Remember" on a visit: she left herself a note for this visit at the client's previous one ("Remember next time"
/// on the record). An organizer's mark, never a clinical one; the note itself is read by VoiceOver with the visit and
/// shown in full on Before you start. `roseDeepText` on `roseDeepWash`, measured by the contrast tests. Compact, it is
/// Before you start's own symbol for the note (`Icon.history`) in the same colours, for a block too narrow for the
/// word (two visits side by side).
struct RememberChip: View {
    var isCompact = false

    var body: some View {
        Group {
            if isCompact {
                Image(icon: .history)
                    .iconFont(11, weight: .semibold)
                    .padding(Spacing.xxs)
                    .background(Palette.roseDeepWash, in: Circle())
            } else {
                Text("calendar.visit.toRemember")
                    .font(Typography.caption)
                    .lineLimit(1)
                    .padding(.horizontal, Spacing.sm)
                    .padding(.vertical, Spacing.xxs)
                    .background(Palette.roseDeepWash, in: Capsule())
            }
        }
        .foregroundStyle(Palette.roseDeepText)
        .fixedSize()
        .accessibilityHidden(true)
        .accessibilityIdentifier("calendar.visit.remember")
    }
}
