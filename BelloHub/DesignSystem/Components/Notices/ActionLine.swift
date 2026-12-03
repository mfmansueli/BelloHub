//
//  ActionLine.swift
//  BelloHub
//

import SwiftUI

/// Notice level 2 (D126, DESIGN.md "Notice levels"): one line about something waiting, with a colored dot and a short
/// action at the end ("View"), and the whole row is the button. For what she should look at but that does not block
/// her ("2 new · answer and check-in", "iCloud is full"). The words are `ink`; the dot carries the tone and the
/// action word is `roseText` (both measured on the row's surface). At least 44 pt high; the line wraps between words
/// and the action moves under it when both don't fit whole (`ActionLineLabel`, shared with the share fallback).
/// Level 3, the tinted cards, stays `InlineNotice` / `ErrorNotice`.
struct ActionLine: View {
    let text: Text
    var tone = NoticeTone.accent
    /// The action's word; nil says "View".
    var actionTitle: Text?
    /// Something new of a client, in the tone of what waits for her (5B, 5D).
    var isFilled = false
    let identifier: String
    var hint: Text?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ActionLineLabel(text: text, tone: tone, actionTitle: actionTitle, isFilled: isFilled)
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(hint ?? Text(verbatim: ""))
        .accessibilityIdentifier(identifier)
    }
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.md) {
        ActionLine(text: Text(verbatim: "2 new · answer and check-in"), identifier: "preview.new") {}
        ActionLine(
            text: Text(verbatim: "iCloud is full: new changes stay on this iPhone"), tone: .attention,
            identifier: "preview.icloud"
        ) {}
    }
    .padding()
    .background(Palette.bg)
}
#endif
