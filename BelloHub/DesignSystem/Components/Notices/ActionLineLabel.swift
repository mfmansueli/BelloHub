//
//  ActionLineLabel.swift
//  BelloHub
//

import SwiftUI

/// What a notice level 2 line draws (D126): the tone's dot, the words in `footnoteStrong` `ink` and the action's word
/// in `roseText` at the end (under the words when both don't fit whole, `LineWithAction`), on a 44 pt surface row with
/// a hairline. The label of `ActionLine` (a button) and of the share fallback (a `ShareLink`), so both look the same.
/// `isFilled`: something new of a client, in the tone of what waits for her, with no dot and no hairline (5B, 5D).
struct ActionLineLabel: View {
    let text: Text
    var tone = NoticeTone.accent
    /// The action's word; nil says "View".
    var actionTitle: Text?
    var isFilled = false

    private var word: Text {
        let word = actionTitle ?? Text("actionLine.see")
        return isFilled ? word.foregroundStyle(StatusPalette.pending.foreground) : word
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.sm) {
            if !isFilled {
                Circle()
                    .fill(tone.mark)
                    .frame(width: Spacing.sm, height: Spacing.sm)
                    .accessibilityHidden(true)
            }
            LineWithAction(action: .word(word)) {
                text
                    .foregroundStyle(isFilled ? StatusPalette.pending.foreground : Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .font(Typography.footnoteStrong)
        }
        .padding(.horizontal, Spacing.row)
        .padding(.vertical, Spacing.sm)
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        .background(
            isFilled ? StatusPalette.pending.background : Palette.surface,
            in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
        )
        .overlay {
            if !isFilled {
                RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                    .strokeBorder(Palette.hairline, lineWidth: 1)
            }
        }
        .contentShape(RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
    }
}
