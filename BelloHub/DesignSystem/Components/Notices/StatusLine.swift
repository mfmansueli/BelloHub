//
//  StatusLine.swift
//  BelloHub
//

import SwiftUI

/// Notice level 1 (D126, DESIGN.md "Notice levels"): a small icon and one line, no box, for a state that needs no
/// action ("Draft saved at 16:42", "Synced"). Footnote in `ink2` (AA on the screen and on a card), `coralText` when
/// something failed. While a thing is running, a small spinner stands in for the icon. The line wraps between words
/// and is one element for VoiceOver.
struct StatusLine: View {
    let text: Text
    var icon: Icon?
    var tone = NoticeTone.neutral
    var isBusy = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
            if isBusy {
                ProgressView().controlSize(.mini).accessibilityHidden(true)
            } else if let icon {
                // The icon takes the line's font, so it grows with the words.
                Image(icon: icon)
                    .font(Typography.footnote)
                    .accessibilityHidden(true)
            }
            text
                .font(Typography.footnote)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(tone.text)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
#Preview {
    VStack(alignment: .leading, spacing: Spacing.md) {
        StatusLine(text: Text(verbatim: "Draft saved at 16:42"), icon: .check)
        StatusLine(text: Text(verbatim: "Saving…"), isBusy: true)
        StatusLine(text: Text(verbatim: "Not saved"), icon: .alert, tone: .attention)
    }
    .padding()
    .background(Palette.bg)
}
#endif
