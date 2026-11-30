//
//  ActionLineLabel.swift
//  BelloHub
//

import SwiftUI

/// What a notice level 2 line draws (D126): the tone's dot, the words in `footnoteStrong` `ink` and the action's word
/// in `roseText` at the end (under the words when both don't fit whole, `LineWithAction`), on a 44 pt surface row with
/// a hairline. The label of `ActionLine` (a button) and of the share fallback (a `ShareLink`), so both look the same.
struct ActionLineLabel: View {
    let text: Text
    var tone = NoticeTone.accent
    /// The action's word; nil says "View".
    var actionTitle: Text?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.sm) {
            Circle()
                .fill(tone.mark)
                .frame(width: Spacing.sm, height: Spacing.sm)
                .accessibilityHidden(true)
            LineWithAction(action: .word(actionTitle ?? Text("actionLine.see"))) {
                text
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .font(Typography.footnoteStrong)
        }
        .padding(.horizontal, Spacing.row)
        .padding(.vertical, Spacing.sm)
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                .strokeBorder(Palette.hairline, lineWidth: 1)
        }
        .contentShape(RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
    }
}
