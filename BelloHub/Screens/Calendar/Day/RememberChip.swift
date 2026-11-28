//
//  RememberChip.swift
//  BelloHub
//

import SwiftUI

/// "Remember" on a visit: she left herself a note for this visit at the client's previous one ("Remember next time"
/// on the record). An organizer's mark, never a clinical one; the note itself is read by VoiceOver with the visit and
/// shown in full on Before you start. `roseDeepText` on `roseDeepWash`, measured by the contrast tests.
struct RememberChip: View {
    var body: some View {
        Text("calendar.visit.toRemember")
            .font(Typography.caption)
            .foregroundStyle(Palette.roseDeepText)
            .lineLimit(1)
            .padding(.horizontal, Spacing.sm)
            .padding(.vertical, Spacing.xxs)
            .background(Palette.roseDeepWash, in: Capsule())
            .fixedSize()
            .accessibilityHidden(true)
            .accessibilityIdentifier("calendar.visit.remember")
    }
}
